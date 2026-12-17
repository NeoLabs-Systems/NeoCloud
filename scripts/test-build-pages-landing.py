#!/usr/bin/env python3
"""Check Pages routing without requiring browser scripts or a deployed site."""

import runpy
import tempfile
import unittest
from html.parser import HTMLParser
from pathlib import Path
from shutil import copy2
from urllib.parse import urljoin


HERE = Path(__file__).resolve().parent
ADAPT = runpy.run_path(str(HERE / "build-pages-landing.py"))["adapt"]


class Links(HTMLParser):
    def __init__(self, source):
        super().__init__()
        self.attributes = []
        self.feed(source)
        self.close()

    def handle_starttag(self, tag, attrs):
        self.attributes.append((tag, dict(attrs)))


class PagesLandingTest(unittest.TestCase):
    def test_project_and_custom_domain_root(self):
        source = HERE.parent / "landing"
        names = ("index.html", "downloads.html", "404.html")
        originals = {name: (source / name).read_bytes() for name in names}
        for base in ("/NeoCloud", "", "/example/cloud/"):
            with self.subTest(base=base), tempfile.TemporaryDirectory() as directory:
                stage = Path(directory)
                for name in names:
                    copy2(source / name, stage / name)
                ADAPT(stage, base)
                prefix = base.rstrip("/") + "/"
                for name in names:
                    built = (stage / name).read_text(encoding="utf-8")
                    tags = Links(built).attributes
                    self.assertFalse(any(
                        tag == "a" and attrs.get("href", "").rstrip("/") in {"/app", "/status"}
                        for tag, attrs in tags
                    ))
                    if name != "404.html":
                        source_tags = Links(originals[name].decode("utf-8")).attributes
                        start_actions = sum(
                            tag == "a" and "data-start" in attrs and attrs.get("href", "").rstrip("/") == "/app"
                            for tag, attrs in source_tags
                        )
                        install_actions = sum(
                            tag == "a" and "data-start" in attrs
                            and attrs.get("href") == "https://github.com/NeoLabs-Systems/NeoCloud#-install"
                            for tag, attrs in tags
                        )
                        self.assertEqual(install_actions, start_actions)
                        continue

                    invalid_url = "https://example.test" + prefix + "deep/missing/path"
                    targets = {
                        urljoin(invalid_url, url)
                        for _, attrs in tags
                        for url in (attrs.get("src"), attrs.get("href"))
                        if url
                    }
                    self.assertIn("https://example.test" + prefix, targets)
                    for asset in ("assets/logo.svg", "css/fonts.css", "css/styles.css"):
                        self.assertIn("https://example.test" + prefix + asset, targets)
            for name, original in originals.items():
                self.assertEqual((source / name).read_bytes(), original)

    def test_invalid_bases(self):
        for base in ("NeoCloud", "//site.test", "/../NeoCloud", "/NeoCloud?x", "/NeoCloud#anchor"):
            with self.subTest(base=base), self.assertRaises(ValueError):
                ADAPT(Path("unused"), base)


if __name__ == "__main__":
    unittest.main()
