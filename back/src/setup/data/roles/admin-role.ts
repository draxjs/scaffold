import {PermissionService, TenantPermissions, UserPermissions} from "@drax/identity-back"
import {IRoleBase, TenantPolicy} from "@drax/identity-share"
import operatorRole from "./operator-role.js";
import supervisorRole from "./supervisor-role.js";

const FILTER_PERMISSIONS = new Set<string>([
  ...Object.values(TenantPermissions),
  UserPermissions.SwitchTenant
])

const role : IRoleBase = {
  name: "Admin",
  get permissions(): string[] {
    return PermissionService.getPermissions()
        .filter(permission => !FILTER_PERMISSIONS.has(permission))
  },
  childRoles: [
    operatorRole.name,
    supervisorRole.name
  ],
  tenantPolicy: TenantPolicy.Required,
  readonly: true
}

export default role
