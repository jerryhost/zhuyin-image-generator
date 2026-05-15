# Zhuyin Image Generator

這個專案幫助父母快速將文字檔轉成帶有注音的中文圖片，方便列印給已經會注音、但認識中文字數還不夠多的小朋友閱讀。

適合用來製作生活公約、獎勵規則、每日任務、學習提醒等短篇內容。父母只需要編輯文字檔，就能輸出成可分享或列印的 JPG 圖片。

專案使用 Objective-C 與 macOS AppKit 繪製中文、注音與紙張背景。

## 功能

- 讀取 UTF-8 文字檔作為輸入。
- 自動辨識 CJK 中文字元並產生注音。
- 保留數字、標點、空白與換行。
- 輸出檔名格式為 `output-yyyymmdd-random.jpg` 的 JPG 圖片。
- 內建預設範例輸入 `source.txt`。
- 提供範例輸出圖 `examples/example.jpg` 供參考。

## 適合場景

- 生活公約，例如睡前流程、上學準備、家中規則。
- 獎勵規則，例如集點任務、每日挑戰、完成事項清單。
- 親子共讀材料，例如短句練習、簡短故事、學習提醒。

## 系統需求

此專案依賴 macOS AppKit framework，因此需要在 macOS 上建置與執行。

需要的工具：

- macOS
- `clang`
- `make`

## 專案結構

```text
.
├── .gitignore
├── AGENTS.md
├── Makefile
├── README.MD
├── examples/
│   └── example.jpg
├── source.txt
├── source_to_zhuyin_image.m
└── tests/
    └── run_tests.sh
```

- `source_to_zhuyin_image.m`：主要程式碼，負責注音轉換與圖片繪製。
- `source.txt`：預設輸入文字檔。
- `output-*.jpg`：產生的圖片檔，執行後自動建立，不建議提交。
- `examples/example.jpg`：可提交的範例輸出圖，用來展示預期結果。
- `Makefile`：提供建置、執行與清理指令。
- `tests/run_tests.sh`：CLI 與圖片產生流程的 smoke tests。
- `.gitignore`：排除編譯產物與產生的圖片。
- `AGENTS.md`：貢獻者與代理工具的工作指引。

## 建置

```sh
make
```

這會使用下列設定編譯出 `source_to_zhuyin_image` 執行檔：

```sh
clang -fobjc-arc -framework AppKit source_to_zhuyin_image.m -o source_to_zhuyin_image
```

## 執行

使用預設輸入產生圖片：

```sh
make run
```

等同於：

```sh
./source_to_zhuyin_image source.txt
```

也可以指定自己的輸入檔：

```sh
./source_to_zhuyin_image input.txt
```

程式會在目前目錄產生類似 `output-20260515-a1b2c3d4.jpg` 的檔案。若參數數量不正確，或輸入路徑不存在、指向資料夾，程式會輸出提示訊息並停止。

## 測試

```sh
make test
```

這會執行 `tests/run_tests.sh`，確認 CLI 參數驗證、錯誤訊息、輸出檔名格式與圖片檔產生流程。

## 輸入格式

輸入檔應使用 UTF-8 文字。範例：

```text
這是測試用的檔案
1. 每天上課不遲到。
2. 完成每日的回家作業。
```

程式會依照原始換行排列內容，中文會加上注音，其他字元會原樣繪製。

## 清理產物

```sh
make clean
```

這會刪除編譯出的 `source_to_zhuyin_image`、`output-*.jpg` 與舊版預設輸出 `output.jpg`。

## 開發備註

修改注音轉換、CLI 參數或輸出檔名邏輯後，建議執行：

```sh
make test
```

若修改排版或視覺樣式，也建議額外執行 `make run`，並檢查產生的 `output-*.jpg` 是否符合預期。
