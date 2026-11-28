# Example: private

`network_mode = "private"`: a VNet with a delegated Container Apps subnet, a
VNet-integrated PostgreSQL server, and private endpoints (with private DNS)
for Key Vault, the TechDocs storage account and a Premium ACR. Public network
access is disabled on all of them, and the Container Apps environment is
internal.

## Where Terraform runs

Terraform writes secrets to Key Vault over its data plane. Either:

- run Terraform from inside the VNet or a peered network (self-hosted runner),
  and leave `deployer_ip_ranges` empty, or
- set `deployer_ip_ranges = ["<runner egress IP>/32"]`. Key Vault then keeps
  its public endpoint, with the firewall set to deny everything except that
  range.

## Reaching the app

The app's URL resolves only inside the VNet. Two options:

1. **Jump box.** Add a small VM (or Azure Bastion plus a VM) in a new subnet
   of the VNet, or in a peered hub network linked to the environment's private
   DNS zone, and browse to `backstage_url` from there.
2. **Front Door Premium.** Set `enable_front_door = true`. Front Door reaches
   the internal environment over Private Link, and users reach Front Door
   through its WAF. Approve the pending Private Link connection after the
   first apply (see the root README, "Front Door").
