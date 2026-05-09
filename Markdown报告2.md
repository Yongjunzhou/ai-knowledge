# Markdown报告

```mermaid
gantt
    title 新功能模块上线计划
    dateFormat  YYYY-MM-DD
    section 开发阶段
    数据库设计       :a1, 2024-06-01, 5d
    后端API开发      :a2, after a1, 10d
    前端页面开发     :a3, after a1, 8d
    section 测试阶段
    集成测试         :a4, after a2 a3, 5d
    用户验收测试(UAT):milestone, m1, 2024-06-25, 0d
    section 部署阶段
    预发布环境部署   :a5, after m1, 2d
    正式上线         :crit, a6, after a5, 1d
```

```mermaid
graph LR
A[开始] --> B{支持Mermaid?}
B -- 是 --> C[太棒了]
B -- 否 --> D[去学一下]
C --> E[在语雀里画图]
```

- 一级节点
    - 二级节点
- 一级节点

- 一级节点
    - 二级节点
        - 三级节点
        - 三级节点
            - 四级节点
        - 三级节点
    - 二级节点
    - 二级节点

> - 一级节点
>   - 二级节点
>       - 三级节点
>   - 二级节点
