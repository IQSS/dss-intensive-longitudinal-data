"""Build each ZIP from the individual file links in its setup-page table."""

from io import BytesIO
from pathlib import Path
import re
from tempfile import NamedTemporaryFile
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


def build_downloads():
    root = Path(__file__).resolve().parents[1]
    (root / "downloads").mkdir(exist_ok=True)
    sections = re.split(r"^## ", (root / "setup.qmd").read_text(), flags=re.MULTILINE)
    for section in sections:
        bundle = re.search(r"\]\((downloads/[\w-]+\.zip)\)", section)
        if bundle is None:
            continue

        # Each row links its downloadable file in the first column.
        members = re.findall(
            r"^\|\s*\[[^\]]+\]\(((?:data|models)/[\w.-]+)\)",
            section,
            flags=re.MULTILINE,
        )
        if not members or len(members) != len(set(members)):
            raise ValueError(f"Missing or duplicate file entries for {bundle[1]}")

        buffer = BytesIO()
        with ZipFile(buffer, "w") as archive:
            for name in members:
                # Fixed timestamps keep repeat builds byte-for-byte identical.
                info = ZipInfo(name)
                info.external_attr = 0o100644 << 16
                archive.writestr(info, (root / name).read_bytes(), compress_type=ZIP_DEFLATED)

        destination = root / bundle[1]
        content = buffer.getvalue()
        if destination.is_file() and destination.read_bytes() == content:
            continue
        with NamedTemporaryFile(dir=destination.parent, delete=False) as tmp:
            tmp.write(content)
        staged = Path(tmp.name)
        staged.chmod(0o644)
        staged.replace(destination)


if __name__ == "__main__":
    build_downloads()
