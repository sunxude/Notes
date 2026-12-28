---
type: concept
created: 2026-10-21
updated: 2026-10-21
tags: [term]
aliases:
  - "B-Tree"
  - "多路平衡查找树"
sources:
  - "[[sources/数据结构_7777d1]]"

generation_complete: true
---

# B树

## 定义

B树（B-Tree）是一种多路平衡查找树，其每个节点可以包含多个键值和多个子节点，并保持树在所有叶子节点深度上大致平衡。B树通常用于磁盘或其他直接存取辅助设备上的数据存储，通过降低树的高度来减少磁盘 I/O 次数，因此非常适合实现数据库索引和文件系统。

## 关键特征

- **多路结构**：单个节点可存放多个键值（key）与多个子节点，分支因子远大于二叉查找树
- **平衡性**：从根到任意叶子节点的路径长度基本一致，保证查找、插入、删除操作的对数级时间复杂度
- **低树高**：节点容量大使得树高被显著压缩，从而减少访问外存时的磁盘 I/O 次数
- **面向外存优化**：节点大小通常与磁盘页大小对齐，适合块设备读取
- **动态自平衡**：插入与删除通过节点分裂与合并维持平衡，无需整体重建
- **有序性**：节点内键值有序排列，支持范围查询与顺序遍历

## 应用

- **数据库索引**：作为数据库索引优化的关键数据结构，支撑高效的点查询与范围查询
- **文件系统**：用于目录项与元数据的组织，如常见文件系统中的索引结构
- **键值存储与外部存储引擎**：在需要大规模持久化数据的场景下替代内存型查找树
- **需要减少磁盘访问的检索系统**：凡是以块为单位读写、且数据量超出内存容量的场景均适用

## 相关概念

- [[concepts/b+树|B+树]]
- [[concepts/数据库|数据库]]
- [[concepts/树|树]]

## 相关实体

## 来源提及

- "树：一种分层数据结构，包括二叉树、平衡二叉树（如AVL树、红黑树）、B树、B+树、Trie树等。" (Tree: a hierarchical data structure, including binary trees, balanced binary trees (such as AVL trees, red-black trees), B-trees, B+ trees, Trie trees, etc.) — [[算法/数据结构|数据结构]]
- "数据库：使用B树、B+树等数据结构进行索引和查询优化。" (Database: uses data structures such as B-trees and B+ trees for indexing and query optimization.) — [[算法/数据结构|数据结构]]