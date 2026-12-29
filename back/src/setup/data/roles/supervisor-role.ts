
import operatorRole from "./operator-role.js";
import {TenantPolicy} from "@drax/identity-share";

const role = {
  name: "Supervisor",
  permissions: [


  ],
  childRoles: [
    operatorRole.name
  ],
  readonly: true,
  tenantPolicy: TenantPolicy.Required,
}

export default role
