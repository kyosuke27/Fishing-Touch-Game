"""ビルド済みのアセットカタログに釣りゲームの画像が揃っているか確認する。"""

import argparse
import json
import subprocess
from pathlib import Path


def main():
    """カタログを読み、必要な画像が欠けていれば失敗する。"""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalog", type=Path, help="ビルド済みアプリ内の Assets.car")
    args = parser.parse_args()

    # カタログ全体が欠落しても見逃さないよう、主要画面の画像を明示する。
    expected = {
        "HomeBackground", "Logo", "StartFishing", "ShopButton",
        "ListBackground", "Aoisome", "Okiami", "PurchaseButton", "SelectButton",
        "SecretFish", "BaseBar", "TopBar", "TapButton",
    }
    source = Path(__file__).resolve().parents[1] / "Fising-Touch-Game/Assets.xcassets/img"
    expected.update(image.stem for image in source.rglob("*.imageset"))

    metadata = subprocess.check_output(["xcrun", "assetutil", "--info", str(args.catalog)])
    included = {item.get("Name") for item in json.loads(metadata)}
    missing = expected - included
    if missing:
        parser.exit(1, "バンドルにない画像: " + ", ".join(sorted(missing)) + "\n")

    print(f"画像 {len(expected)} 件がアプリのバンドルに含まれています。")


if __name__ == "__main__":
    main()
