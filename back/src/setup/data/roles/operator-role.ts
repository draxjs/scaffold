import {TenantPolicy} from "@drax/identity-share";

const role = {
  name: "Operador",
  permissions: [
  ],
  childRoles: [
  ],
  readonly: true,
  tenantPolicy: TenantPolicy.Required,
}

export default role
