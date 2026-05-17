
---

## 📄 config.md（配置说明）

```markdown
# 配置说明

## 配置文件位置
 系统  路径 
------------
 Windows  `%APPDATA%Appconfig.json` 
 macOS  `~LibraryApplication SupportAppconfig.json` 
 Linux  `~.configappconfig.json` 

## 基础配置示例

```json
{
  server {
    host localhost,
    port 8080,
    ssl false
  },
  database {
    type sqlite,
    path .data.db
  },
  logging {
    level info,
    file .logsapp.log
  }
}