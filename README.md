# jewspoofer
israeli hwid spoofer for wine😻😻😻😻😻

## what it spoofs

- MachineGuid and ComputerName (wine registry)
- VolumeLabel and drive serial (wine C: drive)
- MAC address
- DMI board serial, product UUID, product serial (bind-mounted over sysfs)
- Sentry installation IDs (auto-found in prefix)
- UE4/UE5 crash and log caches

## setup

first download it
```
curl -fsSL https://raw.githubusercontent.com/4rrq/jewspoofer/main/spoof.sh -o spoof.sh
```

now make it executable (obviously)
```
chmod +x spoof.sh
```

then find where system.reg lives. Wine is ~/.wine, Steam/Proton is usually ~/.steam/steam/steamapps/compatdata/<appid>/pfx

## usage
```
sudo ./spoof.sh /path/to/wine/prefix [interface]
```

first arg is where `system.reg` lives, second is your network interface (default is `eno1`). needs sudo for MAC and DMI bind mounts. you probably want a VPN too since most bans are also ip based

`--dry-run` previews the new values and exits before writing anything. no sudo needed.

![](flag_of_israel.webp)
