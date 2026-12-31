# base

Baseline configuration applied to every lab host.

- Installs common packages (vim, curl, tar, firewalld, chrony, container-selinux)
- Sets the system timezone
- Points chrony at the lab's NTP server (skipped on LXC containers, which use the host's clock)
- Ensures firewalld is running; SSH stays allowed by the default zone
- Disables SSH password and keyboard-interactive logins

## Variables

| Variable | Type | Example | Description |
| --- | --- | --- | --- |
| `timezone` | string | `America/Indiana/Indianapolis` | IANA timezone name |
| `chrony_servers` | list of strings | `[192.168.0.30]` | NTP servers for chrony |

## Tags

`time`, `firewall`, `ssh`
