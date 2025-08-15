# CPU Power Manager

🚀 **Intelligent CPU power management for Linux laptops** - Automatically adjusts CPU power limits based on battery charging status to maximize performance when possible.

## 📋 Overview

This tool dynamically manages CPU power limits to provide:
- **Maximum performance** when battery is full (no charging overhead)
- **Balanced performance** during normal charging
- **Battery conservation** when running on battery power
- **Thermal protection** to prevent overheating

## ⚡ Power Modes

| Mode | Power Limit | Usage | Performance Level |
|------|-------------|-------|-------------------|
| **Battery** | 45W | Unplugged | Conservative ⚡ |
| **Normal** | 115W | Charging | Balanced ⚡⚡⚡ |
| **High** | 150W | Battery >95% | Excellent ⚡⚡⚡⚡ |
| **Ultra** | 180W | Battery Full | Maximum ⚡⚡⚡⚡⚡ |

## 🛠️ Features

- ✅ **Automatic power adjustment** based on battery status
- ✅ **Temperature monitoring** with thermal protection
- ✅ **Real-time status display** with colored output  
- ✅ **Manual mode override** for specific use cases
- ✅ **Systemd service** for automatic startup
- ✅ **Intel RAPL** power capping support
- ✅ **Safe power limits** to prevent hardware damage

## 📦 Requirements

- Linux system with Intel CPU (RAPL support)
- Root access (sudo) for power limit adjustments
- `sensors` command for temperature monitoring
- Battery with ACPI support (`/sys/class/power_supply/`)

### Dependencies Installation (Arch Linux)
```bash
sudo pacman -S lm_sensors
```

### Dependencies Installation (Ubuntu/Debian)
```bash
sudo apt install lm-sensors
```

## 🚀 Installation

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/cpu-power-manager.git
cd cpu-power-manager
```

### 2. Make script executable
```bash
chmod +x cpu_power_manager.sh
```

### 3. Test the installation
```bash
./cpu_power_manager.sh status
```

## 📖 Usage

### Manual Commands

```bash
# Show current status
./cpu_power_manager.sh status

# Set specific power modes
./cpu_power_manager.sh battery    # 45W - Battery saving
./cpu_power_manager.sh normal     # 115W - Balanced
./cpu_power_manager.sh high       # 150W - High performance  
./cpu_power_manager.sh ultra      # 180W - Maximum performance

# Start automatic monitoring (runs continuously)
./cpu_power_manager.sh monitor

# Show help
./cpu_power_manager.sh help
```

### Automatic Startup (Systemd Service)

To run automatically on system boot:

```bash
# Install service file
sudo cp cpu-power-manager.service /etc/systemd/user/

# Enable and start service
systemctl --user enable cpu-power-manager.service
systemctl --user start cpu-power-manager.service

# Check service status
systemctl --user status cpu-power-manager.service
```

## 🔧 Configuration

Edit the script to customize power limits for your hardware:

```bash
# Configuration section in cpu_power_manager.sh
NORMAL_POWER_LIMIT=115000000  # 115W - Normal operation
MAX_POWER_LIMIT=150000000     # 150W - High performance
ULTRA_POWER_LIMIT=180000000   # 180W - Ultra performance
```

## 📊 Example Output

```
=== CPU Power Manager Status ===
AC Adapter: Connected
Battery: Charging at 85%
Current Power Limit: 115W
CPU Temperature: +63.0°C

[12:34:56] Power limit set to 115W - NORMAL MODE (115W) - Charging
```

## ⚠️ Safety Features

- **Temperature protection**: Reduces power if CPU >75°C
- **Battery detection**: Falls back to 45W when unplugged
- **Hardware limits**: Respects CPU manufacturer specifications
- **Graceful fallback**: Continues with last known good settings on errors

## 🎯 How It Works

The script monitors:
1. **AC adapter status** (`/sys/class/power_supply/AC0/online`)
2. **Battery charge level** (`/sys/class/power_supply/BAT0/capacity`)
3. **Battery status** (`/sys/class/power_supply/BAT0/status`)
4. **CPU temperature** (via `sensors`)

Based on these inputs, it adjusts Intel RAPL power limits:
- **PL1** (Package Power Limit 1) - Sustained power
- **PL2** (Package Power Limit 2) - Burst power

## 🏗️ Project Structure

```
cpu-power-manager/
├── cpu_power_manager.sh      # Main script
├── cpu-power-manager.service # Systemd service file
├── README.md                 # This file
├── LICENSE                   # MIT License
└── install.sh               # Installation script
```

## 🧪 Tested Hardware

- Intel Core i9-13900H (ASUS laptops)
- Intel Core i7-12th gen series
- Intel Core i5-11th gen series

*Should work with any Intel CPU supporting RAPL power capping*

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Intel RAPL (Running Average Power Limit) documentation
- Linux power management subsystem
- `lm-sensors` project for temperature monitoring

## 🐛 Issues & Support

If you encounter any issues:
1. Check that your CPU supports Intel RAPL
2. Ensure you have root privileges for power adjustments
3. Verify `/sys/class/powercap/intel-rapl*` files exist
4. Open an issue with your hardware details and error messages

---

**Made with ❤️ for Linux laptop performance optimization**
