# Paper-Style Math Formulas for Claude Code

**让 AI 的回答和它写的文档里，公式都长得像论文。**

[English](README.md) | 简体中文

`paper-style-math-formulas`（原名 `paper-math`）是一个 [Claude Code](https://claude.com/product/claude-code) 的 skill。回答或文件里只要有公式，它就让 agent 用真正的 LaTeX 来写。在对话里，公式由客户端排版（行内 `$…$`，独立公式 `$$…$$`，推导一行一步），中间不再绕一个 PDF；你要文档时，它用 xelatex 编译成 PDF，并在交付前先看一遍渲染出来的页面。公式不再写成纯文本或 Unicode，也不会把没人渲染的 `$…$` 原样丢给你。

## 要解决的问题

让 agent 推一个公式，结果通常是下面几种之一：

- 纯文本或 Unicode：

  ```text
  ∇θ J(θ) = E_{τ~pθ}[ Σ_{t=0..T} γ^t ∇θ log πθ(a_t | s_t) G_t ]
  ```

- 把 TeX 源码丢进一个根本不渲染它的地方；
- 文档编辑器只渲染一部分。Claude 的 Docs 连接器（截至 2026 年 12 月）里，只有独立成行的公式块（`latex` 代码块）才显示成公式，句子里的行内公式仍是纯文本。

## 前后对比

**在对话里。** 同一个请求，同一个 app（Claude 桌面 app 的 Code 标签）：解释并推导信息论中最重要的公式。两张图截取的是两次独立回答里的一段（从推导的第 3 步开始），所以措辞不同。

没有这个 skill 时，公式是代码块里的纯文本和 Unicode：下标写成 `nᵢ`，求和写成 `Σᵢ`，每一步的依据是右边方括号里的文字。

![之前：推导里的公式写成代码块里的 Unicode 文本](assets/chat-before.png)

用了这个 skill 后，同样的步骤排成了公式：一行一步，按 `=` 对齐，每行后面写依据，末尾带公式编号。

![之后：同一段推导，公式经过排版，一行一步](assets/chat-after.png)

**排成 PDF。** 你要文档时，skill 会改出 PDF。上面纯文本例子里的策略梯度推导，排出来是这样：

![策略梯度定理及其证明的开头，由 paper-style-math-formulas 排版](assets/policy-gradient-zh.png)

完整示例见 [examples/policy-gradient-zh/policy-gradient.pdf](examples/policy-gradient-zh/policy-gradient.pdf)（[源码](examples/policy-gradient-zh/policy-gradient.tex)），旁边还有一份英文版 [examples/policy-gradient-en](examples/policy-gradient-en)。

## 它做什么

1. **先选交付渠道**：

   | 交付物 | 做法 |
   | --- | --- |
   | 聊天回复：提问、讲解、推导、证明，不论多长 | 直接在回复里写 `$…$` 与 `$$…$$`，推导一行一步；你不要文件就不出 PDF |
   | 你要求以文件交付的文档、笔记、报告、讲义 | 用 LaTeX 排成 PDF |
   | Markdown 文件（Obsidian、GitHub、VS Code） | `$…$` 与 `$$…$$`，只写纯 TeX，不用自定义宏 |
   | Claude Docs | 只用独立成行的公式块（`latex` 代码块）；推导多的文档改出 PDF |

2. **在对话里直接排好版回答。** 回复里是真正的 LaTeX，由客户端渲染：先给出框起来的结论，再用 `aligned` 块写推导，一行一步，每个公式前一句短引入，补充内容放进有标记的块。不需要编译，所以不用等。
3. **要文档时，从模板写 LaTeX。** [`template-zh.tex`](skills/paper-style-math-formulas/template-zh.tex)（`ctexart`，中文或中英混排）和 [`template-en.tex`](skills/paper-style-math-formulas/template-en.tex)（`article`）。两份都带 amsmath 全家桶、共用一个计数器的定理/引理/定义/证明环境、几条常用宏（`\E`、`\dd`、`\argmax`、`\coloneqq` 等）和紧凑的标题块。
4. **编译并看结果。** [`build.sh`](skills/paper-style-math-formulas/build.sh) 调用 `latexmk -xelatex`，只打印错误和要紧的警告（行溢出、缺字形、未定义引用），把 PDF 复制到源文件旁边，并把每一页渲染成 `build/page-N.png`。agent 会打开这些图片，看到问题先修再交付。
5. **两条路线都遵守论文写作习惯**：符号先定义再用，推导按 `=` 对齐、一行一步，算子用正体，源码里不写 Unicode 数学符号；PDF 里只给被引用的公式编号。完整清单见 [SKILL.md](skills/paper-style-math-formulas/SKILL.md)。

文档没问题时 `build.sh` 的输出：

```text
== latexmk exit status: 0
== warnings ==
== result: clean
== pdf: /path/to/notes.pdf (2 pages)
/path/to/build/page-1.png
/path/to/build/page-2.png
```

## 安装

需要：

- [Claude Code](https://claude.com/product/claude-code)。
- 聊天回复：一个会渲染 `$…$` 公式的客户端。Claude 桌面 app 的 Code 标签可以（见“测试范围”）；纯终端不会渲染，只显示原始 TeX，那里请改要 PDF。
- 出 PDF：带 `xelatex` 和 `latexmk` 的 TeX 发行版（MacTeX、TeX Live 或 TinyTeX）。模板只用 `amsmath`、`amssymb`、`amsthm`、`bm`、`xcolor`、`hyperref`，中文模板另外需要 `ctex`。
- PDF 的页面图片：macOS。图片由一个很小的 Swift 辅助程序渲染，装了 `swiftc`（Xcode Command Line Tools）就能出所有页；没有的话只能通过 `sips` 得到第 1 页。

```bash
git clone https://github.com/XuyangZz/paper-style-math-formulas-skill.git
mkdir -p ~/.claude/skills
cp -R paper-style-math-formulas-skill/skills/paper-style-math-formulas ~/.claude/skills/
```

然后开一个新的 Claude Code 会话，skill 会以 `paper-style-math-formulas` 的名字出现。检查 TeX 是否可用：

```bash
command -v latexmk xelatex
```

更新时先拉取，再复制一遍：

```bash
git -C paper-style-math-formulas-skill pull
rm -rf ~/.claude/skills/paper-style-math-formulas
cp -R paper-style-math-formulas-skill/skills/paper-style-math-formulas ~/.claude/skills/
```

如果你装的是旧名字 `paper-math`，先删掉那个文件夹（`rm -rf ~/.claude/skills/paper-math`），再把 `CLAUDE.md` 规则里的 skill 名字改成 `paper-style-math-formulas`。

## 使用

skill 靠自己的描述被触发，直接提需求就行。提问会直接在对话里得到回答：

> 信息论里最重要的公式是什么？推导一下。

agent 在回复里写真正的 LaTeX，由客户端排版，不生成任何文件。要文档就会得到 PDF：

> 把策略梯度定理的推导整理成一份简短的 PDF 笔记。

agent 会复制模板、写 `.tex`、编译、看页面，最后交给你 `notes.pdf` 和 `notes.tex`。

想让它每次都生效，而不是等 Claude 自己判断要不要用，把下面这段加进 `~/.claude/CLAUDE.md`（中英文两版都在 [snippets/global-rule.md](snippets/global-rule.md)）：

```markdown
## 数学公式排版

只要输出里有公式或推导,按 `paper-style-math-formulas` skill 做:

- 对话里的回答直接用 LaTeX 写:行内 `$…$`,独立公式 `$$…$$`,推导一行一步。除非我要文件,不要生成 PDF。不要用纯文本或 Unicode 写公式。
- 我要文档(笔记、报告、讲义、证明)时,用 LaTeX 写,编译成 PDF,并看渲染结果确认没问题。不放进 Claude Docs(Docs 里行内公式渲染不出来),除非我明确要求。
- Markdown 文件里的公式用 `$…$` / `$$…$$`。
- 如果我说对话里的公式显示成了原始 TeX,就改出 PDF。
```

也可以自己运行编译脚本：

```bash
bash ~/.claude/skills/paper-style-math-formulas/build.sh notes.tex                        # 得到 notes.pdf 和 build/page-N.png
PAPER_MATH_NO_IMAGES=1 bash ~/.claude/skills/paper-style-math-formulas/build.sh notes.tex  # 只编译和检查
```

`build.sh doc.tex [scale] [max_pages]` 可以指定图片缩放（默认 2）和最多渲染的页数（默认 6）。

## 自定义

- **纸张。** 模板默认 A4，要用 US Letter 就把 `a4paper` 改成 `letterpaper`。
- **宏。** 改模板开头的 “math macros” 一段，名字取短并保持一致。
- **额外的宏包。** 先用 `kpsewhich 包名.sty` 确认已安装。模板刻意避开了精简版 TeX Live 可能没有的包（比如 `mathtools`），所以 `\coloneqq` 是手工定义的。
- **为什么用 xelatex。** 中文要靠它加 `ctex`；英文文档也能用它编译。

## 仓库内容

```text
skills/paper-style-math-formulas/    skill 本体：SKILL.md、build.sh、pdf2png.swift、template-en.tex、template-zh.tex
examples/                            策略梯度定理的推导，中英文各一份（.tex 和 PDF）
tests/selftest.sh                    编译两份模板和两份示例，并检查故意写坏的文件会被报出来
snippets/                            可选的全局规则（放进 CLAUDE.md）
assets/                              本 README 用到的图片
```

## 测试范围

聊天回复：在 Claude 桌面 app 的 Code 标签里测试过。行内 `$…$`、独立公式 `$$…$$` 和 `aligned` 块（含 `\frac`、`\sum`、`\log`、`\mid`、`\,`）都能排成公式。skill 用到的其他常见命令（`\boxed`、`\operatorname`、`\text`）预期可用，但没有逐个确认。终端版 Claude Code 我没有试过，预期只会显示原始 TeX。skill 看不到客户端怎么渲染回复，所以只写纯 TeX，并靠你在公式显示成原始文本时告诉它。

PDF：macOS 上的 Claude Code，TinyTeX（TeX Live 2026，latexmk 4.89）。`bash tests/selftest.sh` 会编译两份模板和两份示例（均无警告），检查故意写坏的文件被正确报出，并检查页面图片能生成。

未测试：Linux、Windows、Claude Code 以外的 agent、其他聊天客户端，以及通过 pandoc 输出 Word。`SKILL.md` 用的是通用的 Agent Skills 目录结构，也许能在别处加载，但我没有试过。中文模板依赖 `ctex` 自动选用 macOS 自带的宋体、黑体和楷体。

两条路线都不检查数学本身：构建只检查排版，对话里则什么都不检查。agent 仍可能推错某一步，证明还是要自己读一遍。

## 相关项目

[amelieloher/math-paper-skills](https://github.com/amelieloher/math-paper-skills) 提供用 LaTeX 写研究型数学内容的 agent skills，侧重写论文；`paper-style-math-formulas` 关心的是 agent 交给你的回答和文档里，公式能不能排对、排好看。

## 许可证

[MIT](LICENSE) © 2026 XuyangZz
