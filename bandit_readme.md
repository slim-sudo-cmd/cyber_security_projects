# >>> Script Title : Bandit SSH & Vault Launcher (`bandit.sh`)

• A Bash CLI helper for tracking OverTheWire **Bandit** level passwords/flags and launching SSH sessions over Tor (`127.0.0.1:9050` via `socat`).

# >>> Features :
    • Tor Readiness Check: 
        Checks if `tor` is running and starts it in the background if needed.
    • Local Password Vault (`.Bandit_Vault.txt`):
        Stores and retrieves level passwords (`<level>:<password>`) and audits a requested level range.
    • Guided Level Flow:
        Prompts to audit saved passwords, enter a target level, save new passwords when missing, and advance to the next level.

# >>> Requirements :
    • `bash` (4.3+ recommended due to `local -n` nameref usage in `input_helper`)
    • `tor` and `socat`
    • `openssh` (`ssh`), plus optional `sshpass` for automated password entry
    • Standard coreutils (`awk`, `grep`, `pgrep`, `tr`, `sleep`)

# >>> Usage :
    Make the script executable:
        -> bash : chmod +x bandit.sh







