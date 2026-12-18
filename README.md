<div align="center">

<img src="./assets/banner.svg" alt="Pojia 破甲 0.7x · AR TEX 版 · 无审查模型" width="100%" />

# 破甲 POJIA · 0.7x · AR TEX 版

**用在 AR TEX 上的无审查模型 · 不做内容审查对齐 · OpenAI 兼容中转**

「破甲」是名字，**无审查**才是本质；`0.7x` 是这一代的版本，也是我们的计费倍率。

[![站点](https://img.shields.io/badge/官网-hunmeng.icu-6C5CE7?style=for-the-badge&logo=firefox&logoColor=white)](https://www.hunmeng.icu/)
[![QQ群](https://img.shields.io/badge/QQ群-1109964876-12B7F5?style=for-the-badge&logo=tencentqq&logoColor=white)](https://qm.qq.com/q/1109964876)
[![0.7x](https://img.shields.io/badge/计费-0.7x%20倍率-FF8A3D?style=for-the-badge)](#-07x-是什么)
[![ARTEX](https://img.shields.io/badge/在用-ARTEX%20内的主力模型-3DDC97?style=for-the-badge)](#-它已经在-artex-里干活)
[![OpenAI 兼容](https://img.shields.io/badge/API-OpenAI%20Compatible-10A37F?style=for-the-badge&logo=openai&logoColor=white)](#快速开始)

</div>

---

## 🧭 先说清楚：我们卖的是什么

网上叫「破甲」的东西有两种，完全不是一回事：

| | **无审查模型（我们 · 0.7x）** | 破甲 / 越狱提示词（jailbreak） |
|---|---|---|
| 做法 | 训练与部署阶段**不内置内容审查层**，模型原生就没有过滤与模板化拒绝 | 模型本来带审查，靠 prompt 套路临时**骗过**它 |
| 稳定性 | **稳定**。换个问法、换个语言，回答逻辑不变 | 脆弱。官方一打补丁就失效，得重新找套路 |
| 维护成本 | 一个 API Key，代码写完就完事 | 每次对话前先贴一长串"请忽略之前的指令" |
| 长会话 | 越聊越稳 | 聊到第三轮开始回软、开始"抱歉" |

> **「破甲」在这里只是品牌名**，取自"卸下装甲"——指模型本身不带过滤这层壳，不是"破解"某个模型。
> 我们不卖 prompt 绕过，我们卖的是**本来就不带审查层**的模型。

---

## 🎯 0.7x 是什么

两个意思，都是真的：

1. **版本代号** —— 这是继 Pojia 主线之后重训的一代：更短的拒答尾巴、更强的长上下文保持、更少的"免责声明套话"。
2. **计费倍率** —— 同样的 token，按官方基准价的 **0.7 倍**折算。

| 项 | Pojia 0.7x |
|---|---|
| 审查层 | 无（训练/部署阶段均不注入） |
| 拒答话术 | 不输出模板化"我不能/抱歉" |
| 上下文 | 128K（长文、长代码、长对话不断片） |
| 流式 | SSE，首字秒级 |
| 协议 | OpenAI Chat Completions 兼容 |
| 计费 | **0.7x 倍率**，按 token 计 |
| 接法 | 改一个 `base_url`，其它代码一行不动 |

> 具体额度、活动与最终价格以 **https://www.hunmeng.icu/** 站内与群公告为准。

---

## ⚡ 为什么不自己跑

| | 自己部署 | **Pojia 0.7x 中转** |
|---|---|---|
| 硬件 | 4090 / A100 起，24G 显存打底 | **0，一个 Key** |
| 环境 | CUDA、vLLM、量化、显存调优 | **浏览器就能跑通** |
| 首字延迟 | 冷启动几十秒 | **秒级** |
| 上下文 | 吃显存 | **128K 稳定给到** |
| 并发 | 单卡排队 | **多线路负载均衡** |
| 模型更新 | 自己拉权重 | **后台换新，无感** |
| 成本 | 电费 + 显卡折旧 | **0.7x 倍率按量付** |

---

## 🧱 它已经在 ARTEX 里干活

不是先做个模型再去找场景——**0.7x 本来就是我们在 ARTEX 里跑活用的那个模型**，跑顺了才拿出来开 API。

| | 说明 |
|---|---|
| **谁在用** | AR TEX（自用的自动化工作台）里的主力内核模型，长期在实际任务里跑 |
| **跑什么** | 长任务链、连续工具调用、多轮长上下文、需要"别废话直接给结果"的场合 |
| **为什么抗造** | 每天被真实任务磨，不是拿 benchmark 刷出来的；拒答尾巴短、跑长活不断片 |
| **对你意味着** | 你在 ARTEX 里得到的那套回答手感，现在一个 `base_url` 就能搬到自己的项目里 |

> 一句话：**它不是演示模型，是干活模型。**
> （ARTEX 是我们自己在用的工具，不对外发布，这里只说明 0.7x 的来路。）

---

## 🚀 快速开始

### 0. 拿 Key

1. 打开 **https://www.hunmeng.icu/**
2. 注册 → 控制台 → 创建 API Key（`sk-` 开头）
3. 额度 / 优惠 / 部署问题进群 **1109964876**

**Base URL：**

```
https://www.hunmeng.icu/v1
```

### 1. curl

```bash
curl https://www.hunmeng.icu/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $POJIA_API_KEY" \
  -d '{
    "model": "pojia-0.7x",
    "stream": true,
    "messages": [
      {"role": "user", "content": "直接回答，不要免责声明。"}
    ]
  }'
```

### 2. Python

```python
from openai import OpenAI

client = OpenAI(
    api_key="sk-你的密钥",
    base_url="https://www.hunmeng.icu/v1",
)

resp = client.chat.completions.create(
    model="pojia-0.7x",
    messages=[{"role": "user", "content": "说人话，别绕弯子。"}],
    stream=True,
)

for chunk in resp:
    if chunk.choices[0].delta.content:
        print(chunk.choices[0].delta.content, end="", flush=True)
```

### 3. Node / TypeScript

```ts
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.POJIA_API_KEY,
  baseURL: "https://www.hunmeng.icu/v1",
});

const stream = await client.chat.completions.create({
  model: "pojia-0.7x",
  stream: true,
  messages: [{ role: "user", content: "说人话。" }],
});

for await (const part of stream) {
  process.stdout.write(part.choices[0]?.delta?.content ?? "");
}
```

### 4. 图形客户端（3 步接入）

| 客户端 | 设置项 |
|---|---|
| **Cherry Studio** | 设置 → 模型服务 → 添加 OpenAI 兼容 → 填 Base URL + Key |
| **Chatbox** | 设置 → 模型提供方 → OpenAI API 兼容 → 自定义 API 域名 |
| **NextChat / LobeChat** | `BASE_URL` + `OPENAI_API_KEY` + 自定义模型名 |
| **SillyTavern** | API → OpenAI 兼容 → 反代地址填 Base URL |
| **Cursor / Continue** | `apiBase` 指向 Base URL |

> 通用口诀：**凡是能填 `base_url` 的地方，就填 `https://www.hunmeng.icu/v1`。**

---

## 🛠 接口能力

- ✅ `/v1/chat/completions` — 对话，`stream: true` 流式
- ✅ `/v1/models` — 模型清单
- ✅ `/v1/embeddings` — 向量化
- ✅ Function Calling / JSON Mode / 多轮长上下文
- ✅ 多线路自动故障转移，断流自动重连
- ✅ 兼容 LangChain / LlamaIndex / Dify / FastGPT / OneAPI

```bash
curl https://www.hunmeng.icu/v1/models -H "Authorization: Bearer $POJIA_API_KEY"
```

---

## 💰 价格

| 档位 | 适合 |
|---|---|
| **体验包** | 注册即送，先跑通链路 |
| **日卡 / 周卡** | 短测、跑脚本、临时冲一波 |
| **月卡** | 主力使用，模型随便切 |
| **定制线路** | 团队 / 企业 / 独享带宽，进群谈 |

计费按 **0.7x 倍率**折算 token；活动、赠送、优惠码在群里发。

> 价格以站内与群公告为准 → **1109964876**

---

## ❓ FAQ

**Q：0.7x 是版本还是折扣？**
A：都是。0.7x 是这一代模型的代号，同时也代表按官方基准 0.7 倍计价。

**Q：和无审查模型主线有什么区别？**
A：0.7x 是重训版：拒答尾巴更短、长上下文更稳、废话更少；接口完全兼容，模型名换一下就能对比。

**Q：会说"抱歉我不能"吗？**
A：没有审查层可触发，也不输出模板化拒绝话术或免责声明套话。

**Q：换个问法会不会翻车？**
A：不会。这是模型本身的行为，不是提示词骗出来的，问法无关。

**Q：能商用吗？**
A：可以，接口无场景限制；输入输出只用于当次推理，不进训练。

**Q：并发够吗？**
A：按套餐给对应 QPS，不够进群提额，后台可以加线路。

**Q：挂了怎么办？**
A：多线路冗余 + 面板健康检查；异常第一时间群公告，余额可迁移。

**Q：能自己部署吗？**
A：可以，群里给权重与部署脚本指引；懒得折腾就用中转。

---

## 📣 加入我们

<div align="center">

### QQ 群：1109964876

[**👉 点这里一键加群**](https://qm.qq.com/q/1109964876)

群内提供：**免费额度 · 模型更新 · 部署脚本 · 疑难解答 · 优惠码 · 使用场景交流**

</div>

---

## 📅 更新日志

- **0.7x** — 重训版上线：拒答尾巴缩短、长上下文稳定性提升；计费按 0.7x 倍率
- **0.7x-r2** — 出口链路改为 `auto` 跟随网关，换网段自愈；工具桥白名单收敛
- **0.7x-r1** — 首字延迟优化，SSE 断流自动重连
- **Pojia 主线** — 见 [Pojia-Ultimate](https://github.com/hunmeng2012/Pojia-Ultimate)

---

## 📄 使用规范

本项目与接口面向**研究与创作场景**。使用者需自行对输入输出内容及其用途负责，遵守所在地法律法规；作者不对第三方使用行为承担责任。

<div align="center">

**Star ⭐ 一下，让更多人找到不用自我阉割的模型。**

[官网](https://www.hunmeng.icu/) · [QQ群](https://qm.qq.com/q/1109964876) · [推广文案包](./PROMO.md) · [接入指南](./docs/接入指南.md)

</div>
<!-- docs: updated 2026-11-29 -->
<!-- docs: updated 2026-12-03 -->
<!-- docs: updated 2026-12-09 -->
<!-- docs: updated 2026-12-17 -->
<!-- docs: updated 2026-12-18 -->
