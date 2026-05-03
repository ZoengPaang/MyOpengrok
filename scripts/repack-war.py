#!/usr/bin/env python3
import argparse
import os
from zipfile import ZipFile


DEFAULT_CONFIG = b"/var/opengrok/etc/configuration.xml"
WEB_XML = "WEB-INF/web.xml"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("source_war")
    parser.add_argument("target_war")
    args = parser.parse_args()

    config = os.path.abspath(args.config).encode()
    os.makedirs(os.path.dirname(os.path.abspath(args.target_war)), exist_ok=True)

    with ZipFile(args.source_war, "r") as source, ZipFile(args.target_war, "w") as target:
        for item in source.infolist():
            data = source.read(item.filename)
            if item.filename == WEB_XML:
                data = data.replace(DEFAULT_CONFIG, config)
            target.writestr(item, data)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
