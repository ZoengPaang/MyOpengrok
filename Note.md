# 本地 OpenGrok 搭建 SOP

本文记录一套从 0 到 1 搭建本地 OpenGrok 的成功流程，用于快速检索本地 AOSP 源码。

## 1. 目标

在 macOS 上使用 OpenGrok 1.14.11 为本地 AOSP 源码建立索引，并通过浏览器访问本地检索页面：

```text
http://localhost:8080/source/
```

本机源码目录：

```text
/Users/zoengpaang/OrbStack/ubuntu/home/zoengpaang/Work/AOSP/android
```

OpenGrok 工作目录：

```text
/Users/zoengpaang/Workspace/aosp/opengrok
```

## 2. 成功方案概览

最终采用 macOS 原生运行方式：

```text
OpenGrok release tarball
  + Android Studio JBR Java 21
  + Homebrew Universal Ctags
  + Homebrew tomcat@10
  + 独立 CATALINA_BASE
  + launchctl 托管 Web 服务和后台索引任务
```

整体流程：

1. 安装依赖。
2. 下载并解压 OpenGrok。
3. 创建 OpenGrok 数据、配置、日志和 Tomcat base 目录。
4. 生成 `configuration.xml`。
5. 部署 `source.war` 到独立 Tomcat base。
6. 使用 `launchctl` 启动 OpenGrok Web。
7. 使用 `launchctl` 启动后台 AOSP 索引。
8. 等索引完成后，在浏览器中搜索代码。

## 3. 安装依赖

安装 Universal Ctags 和 Tomcat 10：

```sh
brew install universal-ctags tomcat@10
```

Java 使用 Android Studio 自带 JBR：

```text
/Applications/Android Studio.app/Contents/jbr/Contents/Home
```

验证依赖：

```sh
/Applications/Android\ Studio.app/Contents/jbr/Contents/Home/bin/java -version
/opt/homebrew/bin/ctags --version
/opt/homebrew/opt/tomcat@10/libexec/bin/catalina.sh version
```

当前已验证版本：

```text
Java: OpenJDK 21.0.10
Universal Ctags: 6.2.1
Tomcat: 10.1.54
```

## 4. 创建工作目录

进入 OpenGrok 工作目录：

```sh
cd /Users/zoengpaang/Workspace/aosp/opengrok
```

创建目录：

```sh
mkdir -p data etc dist logs launchd scripts
mkdir -p tomcat-base/conf tomcat-base/webapps tomcat-base/work tomcat-base/temp tomcat-base/logs
```

目录用途：

```text
data/         OpenGrok 索引数据
etc/          OpenGrok 配置文件
dist/         OpenGrok 安装包和解压目录
logs/         索引日志
launchd/      launchctl plist
scripts/      管理脚本
tomcat-base/  当前 OpenGrok 专用 Tomcat base
```

## 5. 下载 OpenGrok

下载 OpenGrok 1.14.11：

```sh
curl -L --fail \
  -o dist/opengrok-1.14.11.tar.gz \
  https://github.com/oracle/opengrok/releases/download/1.14.11/opengrok-1.14.11.tar.gz
```

解压：

```sh
tar -xzf dist/opengrok-1.14.11.tar.gz -C dist
```

可选校验：

```sh
shasum -a 256 dist/opengrok-1.14.11.tar.gz
```

期望 SHA-256：

```text
d39030e382664c7cb2e894563e4e7e82fe410cdfd6d5c8b475d8cf7efc30d332
```

## 6. 准备 Tomcat Base

将 `tomcat@10` 的配置复制到当前工作目录的独立 Tomcat base：

```sh
cp -R \
  /opt/homebrew/etc/tomcat@10/logging.properties \
  /opt/homebrew/etc/tomcat@10/catalina.properties \
  /opt/homebrew/etc/tomcat@10/server.xml \
  /opt/homebrew/etc/tomcat@10/jaspic-providers.xml \
  /opt/homebrew/etc/tomcat@10/tomcat-users.xml \
  /opt/homebrew/etc/tomcat@10/jaspic-providers.xsd \
  /opt/homebrew/etc/tomcat@10/context.xml \
  /opt/homebrew/etc/tomcat@10/catalina.policy \
  /opt/homebrew/etc/tomcat@10/web.xml \
  /opt/homebrew/etc/tomcat@10/tomcat-users.xsd \
  tomcat-base/conf/
```

这样可以复用 Homebrew 安装的 Tomcat 程序文件，同时把运行时配置、日志、临时文件和 Web 应用隔离在当前工作目录内。

## 7. 核心环境配置

核心配置文件：

```text
scripts/env.sh
```

关键变量：

```sh
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH="/opt/homebrew/bin:$JAVA_HOME/bin:$PATH"

export CATALINA_HOME="/opt/homebrew/opt/tomcat@10/libexec"
export CATALINA_BASE="$ROOT/tomcat-base"

export OPENGROK_VERSION="1.14.11"
export OPENGROK_HOME="$ROOT/dist/opengrok-$OPENGROK_VERSION"
export OPENGROK_JAR="$OPENGROK_HOME/lib/opengrok.jar"
export OPENGROK_WAR="$OPENGROK_HOME/lib/source.war"

export SOURCE_ROOT="/Users/zoengpaang/OrbStack/ubuntu/home/zoengpaang/Work/AOSP/android"
export DATA_ROOT="$ROOT/data"
export CONFIG_FILE="$ROOT/etc/configuration.xml"
export CTAGS="/opt/homebrew/bin/ctags"
export OPENGROK_URL="http://localhost:8080/source"

export INDEXER_THREADS="${INDEXER_THREADS:-8}"
export INDEXER_MEMORY_MB="${INDEXER_MEMORY_MB:-256}"
export INDEXER_JAVA_OPTS="${INDEXER_JAVA_OPTS:--Xms2g -Xmx8g}"
```

AOSP 索引参数：

```sh
INDEXER_ARGS=(
  -T "$INDEXER_THREADS"
  -m "$INDEXER_MEMORY_MB"
  -e
  --depth 0
  --disableRepository git
  --leadingWildCards on
  -i d:.repo
  -i d:.git
  -i d:out
  -i d:dist
  -i d:.gradle
  -i d:bazel-out
  -i d:node_modules
  -i f:*.apk
  -i f:*.apex
  -i f:*.dex
  -i f:*.class
  -i f:*.o
  -i f:*.a
  -i f:*.so
  -i f:*.jar
  -i f:*.zip
  -i f:*.tar
  -i f:*.gz
  -i f:*.xz
  -i f:*.lz4
  -i f:*.zst
  -i f:*.img
)
```

参数说明：

- `-T 8`: 使用 8 个索引线程。
- `-m 256`: Lucene flush buffer 使用 256 MB。
- `-e`: economical 模式，减少磁盘占用，xref 按需生成。
- `--depth 0`: 不向下发现仓库，适合只做源码内容检索。
- `--disableRepository git`: 不索引 Git 历史，减少首次索引时间。
- `-i`: 忽略 AOSP 构建目录和常见二进制产物。

## 8. 生成 OpenGrok 配置

生成 `etc/configuration.xml`：

```sh
source scripts/env.sh

"$JAVA_HOME/bin/java" $INDEXER_JAVA_OPTS -jar "$OPENGROK_JAR" \
  -s "$SOURCE_ROOT" \
  -d "$DATA_ROOT" \
  -c "$CTAGS" \
  -W "$CONFIG_FILE" \
  --noIndex \
  "${INDEXER_ARGS[@]}"
```

生成成功后应存在：

```text
etc/configuration.xml
```

## 9. 部署 OpenGrok Web 应用

OpenGrok 默认 WAR 中配置路径是：

```text
/var/opengrok/etc/configuration.xml
```

本机需要替换为当前工作目录下的配置：

```text
/Users/zoengpaang/Workspace/aosp/opengrok/etc/configuration.xml
```

当前使用脚本完成 WAR 重新打包：

```text
scripts/repack-war.py
```

部署脚本：

```text
scripts/deploy.sh
```

执行：

```sh
./scripts/deploy.sh
```

执行后应生成：

```text
tomcat-base/webapps/source.war
```

验证 WAR 内配置路径：

```sh
unzip -p tomcat-base/webapps/source.war WEB-INF/web.xml | rg configuration.xml
```

期望看到：

```text
/Users/zoengpaang/Workspace/aosp/opengrok/etc/configuration.xml
```

## 10. 使用 launchctl 托管 Web 服务

Web 服务 plist：

```text
launchd/com.opengrok.aosp.plist
```

核心启动命令：

```sh
source "/Users/zoengpaang/Workspace/aosp/opengrok/scripts/env.sh"
export CATALINA_PID="$CATALINA_BASE/temp/catalina.pid"
exec "$CATALINA_HOME/bin/catalina.sh" run
```

使用 `catalina.sh run` 让 Tomcat 前台运行，并交给 launchd 托管。这样 shell 命令结束后，Tomcat 仍会继续运行。

启动 Web：

```sh
./scripts/start.sh
```

`start.sh` 会自动：

1. 执行 `deploy.sh`。
2. 注册 LaunchAgent `com.opengrok.aosp`。
3. 等待 `http://localhost:8080/source/` 可访问。

验证：

```sh
curl -I http://localhost:8080/source/
```

期望：

```text
HTTP/1.1 200
```

## 11. 启动 AOSP 后台索引

首次 Web 启动后，还需要启动索引。索引完成前，页面能打开但通常搜不到代码。

后台索引 plist：

```text
launchd/com.opengrok.aosp.indexer.plist
```

启动后台索引：

```sh
./scripts/index-background.sh
```

该命令会启动一次性 LaunchAgent：

```text
com.opengrok.aosp.indexer
```

索引日志：

```text
logs/indexer.log
```

查看进度：

```sh
./scripts/status.sh
./scripts/logs.sh
```

索引进行中会看到类似：

```text
Indexer: running under launchd label com.opengrok.aosp.indexer
Progress: 460200 file collection for directory ''
```

索引完成标志：

```text
Indexer finished with success
```

索引完成后刷新：

```text
http://localhost:8080/source/
```

即可开始搜索 AOSP 源码。

## 12. 常用运维命令

进入工作目录：

```sh
cd /Users/zoengpaang/Workspace/aosp/opengrok
```

查看状态：

```sh
./scripts/status.sh
```

查看日志：

```sh
./scripts/logs.sh
```

前台重新索引：

```sh
./scripts/reindex.sh
```

后台重新索引：

```sh
./scripts/index-background.sh
```

停止后台索引：

```sh
./scripts/stop-indexer.sh
```

停止 Web：

```sh
./scripts/stop.sh
```

启动 Web：

```sh
./scripts/start.sh
```

## 13. 验收标准

Web 服务正常：

```text
Tomcat: loaded in launchd as com.opengrok.aosp
Web:    reachable at http://localhost:8080/source/
```

HTTP 探测正常：

```sh
curl -I http://localhost:8080/source/
```

返回：

```text
HTTP/1.1 200
```

索引任务正常：

```text
Indexer: running under launchd label com.opengrok.aosp.indexer
```

索引完成：

```text
Indexer finished with success
```

索引完成后，`data/index` 目录会明显变大：

```sh
du -sh data data/index
```

## 14. 日常使用流程

日常使用只需要：

```sh
cd /Users/zoengpaang/Workspace/aosp/opengrok
./scripts/start.sh
```

浏览器打开：

```text
http://localhost:8080/source/
```

搜索源码时使用页面上的这些字段：

```text
Full Search  搜源码内容，例如 ActivityManager
Definition   搜类/函数/变量定义，例如 ActivityManagerService
Symbol       搜符号引用
File Path    搜文件路径，例如 activitymanagerservice
```

当前配置禁用了 Git 历史索引，因此不要用 `History` 字段搜索源码。`History` 字段用于搜索仓库提交日志，不是源码全文搜索。

可直接访问这些示例确认搜索正常：

```text
http://localhost:8080/source/search?full=ActivityManager
http://localhost:8080/source/search?defs=ActivityManagerService
http://localhost:8080/source/search?path=activitymanagerservice
```

如果 AOSP 源码有大量更新，重新索引：

```sh
./scripts/index-background.sh
```

查看索引进度：

```sh
./scripts/logs.sh
```

不用时停止 Web：

```sh
./scripts/stop.sh
```

## 15. 参考资料

- OpenGrok setup wiki: <https://github.com/oracle/opengrok/wiki/How-to-setup-OpenGrok>
- OpenGrok 1.14.11 release: <https://github.com/oracle/opengrok/releases/tag/1.14.11>
