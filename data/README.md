# data/

実行時に生成されるデータの置き場。**中身はgit管理外**(`.gitkeep`とこのREADMEのみコミットされる)。

| ディレクトリ | 内容 | 補足 |
|---|---|---|
| `hf/` | Hugging Faceモデルキャッシュ (`HF_HOME`) | 初回起動時に `tencent/Hunyuan3D-2.1` (~30GB) が自動DLされる。rembg用u2netモデルも `hf/u2net/` に入る |
| `outputs/` | 生成結果 (コンテナ内 `save_dir` のマウント先) | Gradio/APIで生成したメッシュ・テクスチャが出力される |

- コンテナやイメージを削除しても重みのキャッシュはここに残るため、再ダウンロードは不要。
- 全部消してディスクを空けたい場合: `rm -rf data/hf/* data/outputs/*`(次回起動時に再DLされる)
