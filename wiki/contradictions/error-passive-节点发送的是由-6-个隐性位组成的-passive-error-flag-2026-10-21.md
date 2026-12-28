---
status: detected
detected: 2026-10-21
source_page: "[[concepts/error-flag]]"
source_note: "通信/CAN_FD与STM32_JH11问答整理.md"
---

# Contradiction: Error Passive 节点发送的是由 6 个隐性位组成的 Passive Error Flag，并非始终由节点主动

## 新主张
Error Passive 节点发送的是由 6 个隐性位组成的 Passive Error Flag，并非始终由节点主动发送显性位强制覆盖总线。

## 已有知识
- **显性驱动**：由节点主动发送显性位（dominant），强制覆盖总线上的隐性电平，从而在所有节点范围内可被观测。

## 解决建议


## 来源页面
[[concepts/error-flag]]

---
*Auto-detected on 2026-10-21*
