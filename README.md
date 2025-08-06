# lxc-iptag Management Script

> **A convenience management wrapper for [lxc-iptag](https://github.com/gitsang/lxc-iptag)**

A management script that provides a unified interface for installing, updating, and managing the [lxc-iptag](https://github.com/gitsang/lxc-iptag) service. The lxc-iptag project automatically adds IP address tags to Proxmox LXC containers, making them visible in the Proxmox VE web interface.

## What is lxc-iptag?

[lxc-iptag](https://github.com/gitsang/lxc-iptag) is a service that monitors Proxmox LXC containers and automatically adds their IP addresses as tags in the Proxmox web interface. This makes it much easier to identify containers by their IP addresses without having to log into each container or check network configurations manually.

## Features

- **Easy Installation**: One-command install using official lxc-iptag installer
- **Update Management**: Update to latest version from GitHub
- **Flexible Uninstall**: Choose to keep or remove existing IP tags
- **Status Monitoring**: Comprehensive service and installation status
- **Log Viewing**: Real-time log monitoring
- **Configuration Management**: Edit config with optional service restart
- **Error Handling**: Robust error checking and user feedback

## Requirements

- **Proxmox VE** environment with LXC containers
- **Root or sudo access** for system-level operations
- **Internet connection** for downloading components
- **curl** for downloading scripts and updates (usually pre-installed)

## Installation

1. **Download the management script:**
   ```bash
   wget https://raw.githubusercontent.com/siliconchaos/install-lxc-iptag/main/install-lxc-iptag.sh
   chmod +x install-lxc-iptag.sh
   ```

2. **Install lxc-iptag:**
   ```bash
   sudo ./install-lxc-iptag.sh install
   ```

## Usage

```bash
./install-lxc-iptag.sh {install|update|uninstall|status|config|edit|logs}
```

### Commands

| Command     | Description                                                  |
| ----------- | ------------------------------------------------------------ |
| `install`   | Install lxc-iptag using the official installer               |
| `update`    | Update lxc-iptag script to the latest version                |
| `uninstall` | Remove lxc-iptag (with options for keeping/removing IP tags) |
| `status`    | Show detailed installation and service status                |
| `config`    | Display current configuration file                           |
| `edit`      | Edit configuration file and optionally restart service       |
| `logs`      | Follow service logs in real-time                             |

### Examples

**Check if lxc-iptag is running:**
```bash
./install-lxc-iptag.sh status
```

**Update to the latest version:**
```bash
./install-lxc-iptag.sh update
```

**Edit configuration:**
```bash
./install-lxc-iptag.sh edit
```

**View real-time logs:**
```bash
./install-lxc-iptag.sh logs
```

**Uninstall with options:**
```bash
./install-lxc-iptag.sh uninstall
# Choose option 1 (keep IP tags) or option 2 (remove all tags)
```

## Default Configuration

The service monitors these IP ranges by default:

- **192.168.0.0/16** - Private Class C networks
- **172.16.0.0/12** - Private Class B networks  
- **10.0.0.0/8** - Private Class A networks
- **100.64.0.0/10** - CGNAT range (includes Tailscale, Netbird, etc.)

You can modify these ranges using `./install-lxc-iptag.sh edit`.

## Service Management

After installation, lxc-iptag runs as a systemd service:

- **Service file:** `/etc/systemd/system/lxc-iptag.service`
- **Configuration:** `/usr/local/etc/lxc-iptag.conf`
- **Binary:** `/usr/local/bin/lxc-iptag`

Manual service commands:
```bash
# Check status
systemctl status lxc-iptag.service

# View logs
journalctl -u lxc-iptag.service -f

# Restart service
systemctl restart lxc-iptag.service
```

## Uninstall Options

The script offers two uninstall modes:

1. **Basic uninstall** - Removes the service and files but keeps existing IP tags on containers
2. **Complete uninstall** - Removes everything including all IP tags from all containers

## Troubleshooting

**Service not starting?**
```bash
./install-lxc-iptag.sh status
journalctl -u lxc-iptag.service -n 20
```

**Configuration issues?**
```bash
./install-lxc-iptag.sh config
./install-lxc-iptag.sh edit
```

**Need to reinstall?**
```bash
./install-lxc-iptag.sh uninstall
./install-lxc-iptag.sh install
```

## Related Links

- **Main Project**: [lxc-iptag](https://github.com/gitsang/lxc-iptag)
- **Official Documentation**: See the main lxc-iptag repository

## Contributing

This is a management wrapper script. For issues with the core lxc-iptag functionality or if you wish to contribute to lxc-iptag, please refer to the [main project](https://github.com/gitsang/lxc-iptag).

For issues with this management script:
1. Check existing issues in this repository
2. Create a new issue with detailed information
3. Include relevant log output and system information

## License

See [LICENSE](LICENSE) file for details.

---

**Note**: This management script is a community contribution and not officially maintained by the lxc-iptag project. It uses the official lxc-iptag installation methods and scripts.