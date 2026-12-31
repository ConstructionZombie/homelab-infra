# dnsmasq

Internal DNS for the lab domain, run in the `dns` container.

- Creates a record for every host in the inventory from its `ansible_host`, so new hosts get DNS on the next run
- Adds extra names, such as the stable Kubernetes API endpoint
- Answers lab names locally and forwards everything else upstream
- Opens DNS in firewalld

## Variables

| Variable | Type | Example | Description |
| --- | --- | --- | --- |
| `dns_domain` | string | `home.arpa` | Lab domain |
| `dns_upstream_servers` | list of strings | `[192.168.0.1, 1.1.1.1]` | Resolvers for names outside the lab |
| `dns_extra_records` | list of dicts (`name`, `ip`) | `[{ name: k8s-api, ip: 192.168.0.210 }]` | Names that don't map to an inventory host |
