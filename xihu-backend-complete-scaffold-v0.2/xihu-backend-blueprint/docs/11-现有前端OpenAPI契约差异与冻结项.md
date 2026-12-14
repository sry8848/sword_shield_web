# 11 待确认事项与契约差异

> 本文中的接口路径、响应格式和实现进度属于历史骨架。增强版以独立仓库的[浏览器契约](https://github.com/Hanako-777/sword-shield-web/blob/main/openapi/openapi.yaml)和[网关内部契约](https://github.com/Hanako-777/sword-shield-web/blob/main/openapi/internal.yaml)为准。

下表记录整理时发现的未决问题。旧 v0.2 文档编号对应整理前的版本（Git 提交 `0756c0b`）。[资料权威边界](../README.md#资料的权威边界)说明确认后应更新哪份资料。

## 待确认事项

| 事项 | 现有资料与差异 | 待确认结论 |
| --- | --- | --- |
| 首期角色与权限配置 | 已确认三个固定角色 SUPER_ADMIN、EVENT_OPERATOR、CHECKIN_STAFF，不做动态配置。 | 参照现行登录业务设计与 03 固定角色矩阵。 |
| 核验的场次范围 | 核验员仅操作明确授权场次；Activity 维护关系。 | 系统管理员在 B27 通过 Activity 的场次授权接口查询、保存和撤销。领取点授权后置。 |
| 登录与会话 | Portal 维持 10 秒刷新宽限期；Admin 纯 Redis Session + Gateway ForwardAuth，无刷新接口。 | 见[当前业务设计](../../../docs/设计/登录设计/登录设计_2026-11-25_16-17.md)与[认证 OpenAPI](../../../xihu-jian-frontend/openapi/openapi.yaml)。 |
| 核验流程与指标口径 | 旧 v0.1 验收和 v0.2 的 11 提及预览与确认，OpenAPI 草案以一次 `POST /admin/check-ins` 完成核验。统计草案仍有口径待确认。 | 核验是否分步、凭证规则、名额与取消、报名及到场指标口径按[接口待确认事项 D05–D07、D10–D11、D17](../../../xihu-jian-frontend/docs/14-待确认事项.md)确认。 |
| 显式拒绝和多来源授权 | MVP 不实现。 | 有真实需求再评审。 |
| 未来领域交界 | 旧 v0.2 的 01 同时提到 Activity 和 Interaction 的场次订阅，将限量预约与支付合并列出。产品评审提出了[职责拆分建议](../../../docs/功能模块清单与微服务划分评审.md)。旧 01 将组织成员列在 Identity，Organization 骨架也包含成员职责。 | 在启用相关能力前，确认场次订阅、限量业务订单及组织成员存储的唯一所有者，以及 Organization 与 Identity 的部署关系。 |
| 多租户与审批方案 | 旧 v0.2 的 03、10 保留多种租户部署方式和审批实现。 | 业务启用前确认租户部署与账号模型、审批接入范围和版本迁移方案。实现候选见[参考](07-参考开源实现与取舍.md)。 |
| 工程技术基线 | v0.1 记录了旧版 Spring 兼容基线，当前 v0.2 Maven 版本声明已经调整。项目 [AGENTS.md](../../../AGENTS.md)明确本次课设没有 SQL Server 选型要求，早期骨架演示使用 MySQL。 | 正式开发采用的依赖兼容组合和目标数据库以专项验证及评审结论为准。 |


## 骨架与 OpenAPI 的实施差距

当前骨架保留 Gateway、Identity 和 Activity 的启动入口与健康检查，以及通用响应类型。账号会话、角色权限、场次、报名、凭证、核验和统计等对外 API 随正式用例实现。端点、DTO 和响应行为以 [OpenAPI](../../../xihu-jian-frontend/openapi/openapi.yaml) 为准。当前启动与构建方式见 [README](../README.md#骨架实现状态与本地验证)，早期演示的验证范围见 [VALIDATION.md](../VALIDATION.md)。
