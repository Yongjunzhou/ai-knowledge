# 项目文档导航


## 架构流程图1

```mermaid
graph TD
    A["安装指南"]
    B["配置说明"]
    A --> B
```


## 架构流程图2

```mermaid
graph TD
    A[<a href='install.md'>📄 安装指南</a>]
    B[<a href='config.md'>⚙️ 配置说明</a>]
    A --> B
```


## 架构流程图3

```mermaid
graph TD
    A[<a href='#架构流程图1'> 架构流程图1</a>]
    B[<a href='#架构流程图2'> 架构流程图2</a>]
    A --> B
```


## <a href='#架构流程图1'>架构流程图4 </a>

```mermaid

graph TD
    A["📄 安装指南"]
    B["⚙️ 配置说明"]

    A --> B

    click A "install.md" "打开安装指南"
    click B "config.md" "打开配置说明"
```

