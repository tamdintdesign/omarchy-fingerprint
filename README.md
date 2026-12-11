# Fingerprint Reader for Omarchy

An Omarchy 4.6 bar widget for checking a fingerprint reader, enrolling a finger through Omarchy's native setup, and testing fingerprint recognition.

## Install

```sh
omarchy plugin add https://github.com/tamdintdesign/omarchy-fingerprint.git --enable
omarchy bar put mus.fingerprint --section right
```

Click the fingerprint icon to check whether the sensor is available to fprintd and how many fingers are enrolled. **Set up a fingerprint** opens Omarchy's native enrollment panel. **Test a fingerprint** opens a terminal and runs `fprintd-verify` for your account.

## Requirements and behavior

- Omarchy 4.6 with the Omarchy shell and its native fingerprint setup.
- `fprintd` with a driver that supports your reader.
- Bash and the system commands `timeout`, `id`, and `awk` for the status check. `lsusb` from `usbutils` optionally detects the Synaptics USB sensor `06cb:00b7` when its driver is unavailable.
- `xdg-terminal-exec` opens the verification terminal.

The widget checks status when opened or refreshed. It displays the number of enrolled fingers and whether Omarchy has installed the lock screen's fingerprint PAM profile. The selected verification action communicates locally with fprintd. Enrollment and any authentication changes run through Omarchy's own setup flow after the user selects that action. The widget includes neither a fingerprint driver nor sensor firmware.

Tested on Omarchy 4.6.1 with a Synaptics Validity VCSFW sensor. The reader used for testing already had a compatible driver configured.

## Remove

```sh
omarchy plugin remove mus.fingerprint
```

Removing the widget leaves enrollments and Omarchy's authentication configuration in place. Use Omarchy's security settings to manage those independently.

## License

[MIT](LICENSE)
