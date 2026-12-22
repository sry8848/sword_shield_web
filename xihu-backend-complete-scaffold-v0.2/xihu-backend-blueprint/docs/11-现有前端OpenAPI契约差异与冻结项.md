# 11 后端技术决策与 OpenAPI 契约差异

> 本文中的接口路径、响应格式和实现进度属于历史骨架。增强版以独立仓库的[浏览器契约](https://github.com/Hanako-777/sword-shield-web/blob/main/openapi/openapi.yaml)和[网关内部契约](https://github.com/Hanako-777/sword-shield-web/blob/main/openapi/internal.yaml)为准。

对外契约见 [OpenAPI 草案](../../../xihu-jian-frontend/openapi/openapi.yaml)。资料归属和变更入口见[后端 README](../README.md#资料的权威边界)。旧 v0.2 编号见整理前的 Git 提交 `0756c0b`。

## 已完成的技术决策

- **持久层与主键。** Spring Boot 4.1.2 与 Spring Cloud 2025.1.4。Identity 使用 MyBatis-Plus Boot 4 Starter 3.5.18.1、MySQL 8 和 Flyway。业务 ID 使用 UUIDv7 字符串，统一由 JUG 5.2.0 生成。详见[工程与编码规范](02-工程与编码规范.md#数据访问与迁移)。
- **Web 基础设施。** `common` 保持框架无关。Identity 与 Activity 通过 `common-servlet-web` 处理通用 MVC 错误，Gateway 使用 WebFlux。
- **日志与会话。** 标准输出使用 SLF4J、Logback，测试和生产使用 Spring Boot ECS JSON。使用 Micrometer Tracing 与 W3C Trace Context。Portal 刷新保留 10 秒宽限期。Admin 采用 Redis Session 与 Gateway ForwardAuth，角色固定为 SUPER_ADMIN、EVENT_OPERATOR、CHECKIN_STAFF。详见[认证职责](03-权限数据范围组织租户审批.md#认证和授权职责)。

## 架构和契约差异

| 状态 | 事项 | 现有依据与下一步 |
| --- | --- | --- |
| 待确认 | D12 核验员场次授权 | 提交 `83822ce` 保留按场次分工的草案。先确认现场是否需要这种分工。确认后再决定 B27 是否纳入查看、分配、撤销，并冻结 Activity 的契约。领取点授权暂缓。 |
| 待确认 | 核验步骤和统计口径 | 旧 v0.1 验收与 v0.2 第 11 章提到预览与确认。OpenAPI 草案按一次 POST 编写。凭证、报名容量和取消、核验与统计口径见 [前端 D05–D07、D10–D11、D17](../../../xihu-jian-frontend/docs/14-待确认事项.md)。 |
| 实施中 | Admin Gateway 契约 | Identity 已提供会话端点与内部校验。补齐 Gateway ForwardAuth、可信身份传递及前后端联调后再验收。 |
| 待实施 | 领域接口 | Activity 已启动并提供健康检查与通用错误响应。场次、报名、核验、统计以及 Identity 账号和角色管理接口待按确认范围实现。 |
| 暂缓 | 显式拒绝与多来源授权 | 首期使用固定角色。新增来源前评审授权模型。 |
| 暂缓 | 未来领域交界 | 场次订阅在 Activity 与 Interaction 的归属、限量订单，以及 Organization 与 Identity 的成员存储和部署关系，待这些业务启用前确认。保留[职责拆分评审](../../../docs/功能模块清单与微服务划分评审.md)。 |
| 暂缓 | 多租户与审批 | 旧 v0.2 03、10 留有候选。启用前确认租户部署、账号模型、审批范围及版本迁移。见[参考与取舍](07-参考开源实现与取舍.md)。 |
