#!/usr/bin/bash

function box () {
    maxlen=0
    for i in "$@"
    do
        if [ ${#i} -gt ${maxlen} ]; then maxlen=${#i}; fi
    done
    printf "\n\u250c"
    for (( i = 0; i < ${maxlen} + 2; i++ )); do printf "\u2500"; done
    printf "\u2510\n"
    for i in "$@"
    do
        printf "\u2502 "
        printf '%s' "${i}"
        spaces=${maxlen}-${#i}+1
        for (( i = 0; i < ${spaces}; i++ )); do printf " "; done 
        printf "\u2502\n"
    done 
    printf "\u2514"
    for (( i = 0; i < ${maxlen} + 2; i++ )); do printf "\u2500"; done
    printf "\u2518"
	printf "\n\n"
}

function cpu_info() {
    cpu_input=$(grep 'MHz\|core id\|processor' /proc/cpuinfo)
    cpu_output=""
    while read -r line
    do
        case ${line} in
            *"MHz"*)
                cpu_output="${cpu_output}freq:$(printf "%10s" ${line} | cut -d':' -f2) MHz\t";;
            *"core id"*)
                cpu_output="${cpu_output}core:$(printf "%4s" ${line} | cut -d':' -f2)\n";;
            *"processor"*)
                cpu_output="${cpu_output}proc:$(printf "%4s" ${line} | cut -d':' -f2)\t";;
        esac
    done <<< ${cpu_input}
}

box "$(date)" " " "Logged in as: $(whoami)@$(hostname)"
data_for_in0=$(sensors | grep in0)
if [[ "${data_for_in0}" ]]; then
	box "$(acpi)" "$(sensors | grep in0)"
fi

data_for_fans=$(sensors | grep RPM)
if [[ "${data_for_fans}" ]]; then
	printf "Fan speeds:\n--------------------------------------------------\n"
	printf "${data_for_fans}\n\n"
fi

data_for_ssd_temps=$(sensors | grep Composite)
if [[ "${data_for_ssd_temps}" ]]; then
	printf "SSD temperatures:\n-------------------------------------------------------\n"
	printf "${data_for_ssd_temps}\n\n"
fi

data_for_cpu_temps=$(sensors | grep Core)
if [[ "${data_for_cpu_temps}" ]]; then
	printf "CPU temperatures:\n----------------------------------------------------------\n"
	printf "$(sensors | grep Core)\n\n"
fi

printf "CPU speeds:\n--------------------------------------------------\n"
cpu_info
printf "${cpu_output}\n"
