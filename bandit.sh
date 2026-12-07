#!/usr/bin/env bash
# ================================
# COLOR CODE
# ================================
SKY_B='\033[1;36m'
YELL='\033[1;33m'
MANG='\033[1;35m'
NC='\033[0;0m'

# =================================
# USER INPUTS
# =================================

#>>> Aids in getting strings inputs from users
input_helper(){
    local prompt=$1
    local condition_func=$2
    local err_msg=$3
    local -n output_val=$4
    local input
    while true ; do
        echo -e "$prompt"
        read -rp ">>> [?] RES :" input 
        if [[ -z "$condition_func" ]] || "$condition_func" "$input" ; then
            output_val="$input"
            return 0
        fi
        echo -e "\n>>> [!] $err_msg !!" >&2
    done
}

# >>> string length validity check
input_validity_check(){
    local str=$1
    [[ "$str" =~ ^[0-9]+$ ]] && (( 10#${str} >= 0 && 10#${str} <= 35 ))
}

# ======================================
# SAVING PASSWORDS & FLAGS
# ======================================

Vault_File="./.Bandit_Vault.txt"
Socks_Host="127.0.0.1"
Socks_Port=9050

# >>> handles getting password
get_password(){
    local level=$1
    if [[ -f "$Vault_File" ]] ;then
        awk -F: -v l="$level" '$1 == l {print $2}' "$Vault_File" | tr -d '[:space:]'
    fi
}

# >>> handles flag password saving
saved_password(){
    local level=$1
    local level_flag=$2
    touch "$Vault_File" 
    chmod 600 "$Vault_File"
    tmp_file=$(mktemp) || return 1
    grep -v "^$level:" "$Vault_File" > "$tmp_file" 2>/dev/null || true
    mv "$tmp_file" "$Vault_File"
    chmod 600 "$Vault_File"
    echo "$level:$level_flag" >> "$Vault_File"
}

start_level=$1
end_level=$2


# STILL UNDER DEVELOPMENT



# ========================================
# VAULT AUDIT & RANGE CHECKER
# ========================================
audit_range(){
    local start_lvl=${1:-0}
    local end_lvl=${2:-35}
    if ! [[ "$start_lvl" =~ ^[0-9]+$ ]] || ! [[ "$end_lvl" =~ ^[0-9]+$ ]]; then 
        echo -e "\n${MANG}>>> Invalid Range to audit the flags !!${NC}"
        return 1
    fi
    for (( lvl=10#${start_lvl} ; lvl<=10#${end_lvl}; lvl++)) ; do
        local pwd
        pwd=$(get_password "$lvl")
        if [[ -n "$pwd" ]]; then
            echo -e "\n${SKY_B}>>> [+] LEVEL $lvl : Saved in Vault ✓${NC}"
        else
            echo -e "\n${SKY_B}>>> [-] LEVEL $lvl : Missing in Vault !! ${NC}"
        fi    
    done
}

# ======================================
# BANDIT LOGINS 
# ======================================

# >>> Handles continue option 
is_continue_option_valid(){
    local option=$1
    [[ "$option" =~ ^[YyNn]$ ]]    
} 

# >>> login continue option
is_login_option_valid(){
    local cont_option=$1
    local continue_option_in
    if [[ "$cont_option" =~ ^[Yy] ]] ; then 
        return
    elif [[ "$cont_option" =~ ^[Nn] ]] ; then
        input_helper "\n>>> Proceed With Level Conquest [y/n]\n" is_continue_option_valid "Enter a valid input" continue_option_in
        if [[ "$continue_option_in" =~ ^[Yy] ]] ;then
            progress_next_level "$cont_option"
        elif [[ "$continue_option_in" =~ ^[Nn] ]] ; then 
            echo -e "\n${SKY_B}>>> Good Bye Have a Nice Time, Signing Out...${NC}" 
            sleep 2
            exit 1
        fi
    fi
}

# >>> getting user inputs
bandit_info(){
    echo -e "\n${YELL}============ • Bandit • Logs • ============${NC}\n"
    local level="$1"
    local range_start=${2:-0}
    local range_end=${3:-35}
    local login_pass_checkout
    local port=2220
    local anonymous_pass="ProxyCommand=socat - SOCKS5-CONNECT:127.0.0.1:%h:%p,socksport=9050"
    local host="bandit.labs.overthewire.org"
    while true ; do 
        echo -e "\n${YELL}>>> [+] Connecting To Over The Wire Server....${NC}\n"
        # >>> password handling
        local current_pass
        local get_pass
        current_pass=$(get_password "$level")
        local host_name="bandit${level}"

        # >>> checking if password is save in GNP
        if [[ -z "${current_pass}" ]]; then
            echo -e "\n${MANG}>>> [!] Ooops No Saved Password for this level !!${NC}\n"
            echo -e "\n${YELL}>>> Hint :\n>>> The Current Level/Prier Level Password is missing in vault\n>>> On Previous Completed Level is where you get the login Password for the suffix Level\n\n>>> Level '0' Password : bandit0${NC}\n"
            input_helper "\n>>> Do you Have the Password (y/n)\n" is_continue_option_valid "Enter a valid input" get_pass
            if [[ "$get_pass" =~ ^[Yy] ]] ; then
                read -rsp ">>> [+] Enter Level ${level} Flag/Password :" current_pass
                saved_password "${level}" "${current_pass}"
                echo -e "\n${SKY_B}>>> [+] Level ${level} Flag/Password Saved to an Encrypted Vault !!${NC}"
                continue
            elif [[ "$get_pass" =~ ^[Nn] ]] ; then 
                echo -e "\n${SKY_B}>>> [!] Suggestion :\n>>> Please Check The saved Password\n>>> Complete the previous Level to get the successive Password ${NC}" 
                input_helper "\n\n>>> Check Saved Flags/Passwords [y/n]" is_continue_option_valid "Enter a valid Input" login_pass_checkout
                if [[ "$login_pass_checkout" =~ ^[Yy] ]] ; then 
                    echo -e "\n${YELL}>>> [+] Displaying VAULT Content...${NC}" 
                    sleep 2 
                    audit_range "$range_start" "$range_end"
                    login_factor "$range_start" "$range_end" "$level"
                    level=""
                    continue
                else
                    sleep 2
                    login_factor "$start_level" "$end_level" "$level"
                    level=""
                    continue
                fi
            fi
        else
            echo -e "\n${SKY_B}>>> Fetching The Saved Password/Flag for Level : ${level} from Vault\n\n>>> Establishing Connection to O.T.W servers...${NC}"
        fi
        sleep 2
        local login_continue_option
        # >>> attempting logins
        if command -v sshpass &> /dev/null ; then
            echo -e "\n${YELL}>>> [+] Initiating Login For Level : $level via OverThe Wire Server ...${NC}" 
            sshpass -p "${current_pass}" ssh -o StrictHostKeyChecking=no -o "${anonymous_pass}" "${host_name}@${host}" -p "${port}" || { echo -e "\n${MANG}>>> [!] SSH PASS logins Failed !!${NC}\n" ; exit 1 ; }
            sleep 2
            input_helper ">>> Continue with Level : $((level+1)) [y/n]" is_continue_option_valid "Enter a valid Option" login_continue_option
            if [[ "$login_continue_option" =~ ^[Yy] ]] ; then
                is_login_option_valid "$login_continue_option"
                level=$(( level+1 ))
                login_continue_option=""
                continue
            else
                is_login_option_valid "$login_continue_option"
                level=""
                login_continue_option=""
                continue
            fi
        else
            echo -e "\n${YELL}>>> [+] TRYING NORMAL LOGIN....${NC}\n${YELL}>>> [+] Initiating Login For Level : $level via OverTheWire Server...${NC}"
            ssh -o StrictHostKeyChecking=no "${anonymous_pass}" "${host_name}@${host}" -p "${port}" || { echo -e "\n${MANG}>>> [!] Ooops Something Went Wrong !!${NC}"; exit 1; }
            sleep 2
            input_helper "Continue with Level : $((level+1)) [y/n]" is_login_option_valid "Enter a valid Option" login_continue_option
            level=""
            login_continue_option=""
            continue
        fi
    done
}

# ======================================
# SERVES AS MAIN MENU
# =======================================

# >>> Handles saved password display
continue_option_check(){
    local start_lvl=$1
    local end_lvl=$2
    local option
    input_helper "\n>>> Check Out The Levels with Saved Password (y/n)" is_continue_option_valid "Enter a valid Input" option
    if [[ "$option" =~ ^[Yy]$ ]]; then
        echo -e "\n${YELL}>>> [+] Displaying VAULT Content...${NC}" 
        sleep 2
        audit_range "$start_lvl" "$end_lvl" 
        return
    elif [[ "$option" =~ ^[Nn]$ ]]; then
        echo -e "\n${YELL}>>> Please Wait...${NC}"
        sleep 1
        return
    fi
}

target_lvl=""

# >>> Links the flow
login_factor(){
    local start_lvl=${1:-0}
    local end_lvl=${2:-35}
    local target_lvl=$3
    local continue_option_in
    while true ; do
        input_helper "\n>>> Do you want to Proceed With Level Conquest [y/n]\n" is_continue_option_valid "Enter a valid input" continue_option_in
        if [[ "$continue_option_in" =~ ^[Yy] ]] ; then 
            input_helper "\n>>> Select the Level You want to Continue with From Saved Password" input_validity_check "Enter a valid Input" target_lvl
            bandit_info "$target_lvl"
            return 0
        elif [[ "$continue_option_in" =~ ^[Nn] ]] ; then
            echo -e "\n${SKY_B}>>> Good Bye & Have A Nice Time ...${NC}" 
            exit 0 
        fi
    done
}

bandit_login(){
    local start_lvl=$1
    local end_lvl=$2;
    local level_check_cont
    while true ; do
        echo -e "\n${YELL}============ • Over • The • Wire • Bandit • Game • ============\n\n${YELL}>>> [+] Checking for TOR Background Running...${NC}"
        if ! pgrep -x tor > /dev/null 2>&1 ; then
            echo -e "\n${YELL}>>> [!] Tor is'nt running !!\n\n>>> [+] Initializing Tor...${NC}"  
            tor > /dev/null 2>&1 & 
            sleep 3            
        else
            echo -e "\n${SKY_B}>>> TOR is Up and Running ✓....${NC}"
        fi
        echo -e "\n${YELL}>>> [+] Please Wait ....${NC}\n"
        if [[ -z "$start_lvl" ]]; then 
            start_lvl=""
            input_helper "\n>>> [+] Enter Your Start Level " input_validity_check "Enter a valid Input" start_lvl
        fi
        if [[ -z "$end_lvl" ]]; then
            end_lvl=""
            input_helper "\n>>> [+] Enter The Last Level You Want To Reach" input_validity_check "Enter a valid Input" end_lvl 
        fi
        if [[ "$start_lvl" =~ ^[0-9]+$ ]] && [[ "$end_lvl" =~ ^[0-9]+$ ]] && (( 10#$end_lvl >= 10#$start_lvl )) ; then 
            input_helper "\n>>> Check the Flags/Password [y/n]" is_continue_option_valid "Enter a valid Input" level_check_cont
            if [[ "$level_check_cont" =~ ^[Yy]$ ]]; then 
                echo -e "\n${SKY_B}>>> [+] Checking Vault For Saved Flags/Password For each Level...${NC}"
                echo -e "\n${YELL}>>> [+] Displaying VAULT Content...${NC}"
                sleep 2
                audit_range "$start_lvl" "$end_lvl"
                login_factor "$start_lvl" "$end_lvl" 
                return
            else
                login_factor "$start_lvl" "$end_lvl" "$target_lvl"
                start_lvl=""
                end_lvl=""
                target_lvl=""
                continue
            fi
        else
            echo -e "\n${MANG}>>> End Level must be Greater than Start Level !!${NC}" 
            start_lvl=""
            end_lvl=""
            target_lvl=""
            continue
        fi
    done
}

bandit_login "$start_level" "$end_level"



