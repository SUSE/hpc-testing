#!/bin/bash
# hpc-testing
# Copyright (C) 2018 SUSE LLC
# 
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# 
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.

DEFAULT_IPPORT1=eth0
DEFAULT_IPPORT2=eth0

export IPPORT1=""
export IPPORT2=""
export DO_MAD=0

source $(dirname $0)/helpers/common.sh
load_helpers $(dirname $0) "common" "rxe"

usage(){
    echo "Usage: ${0} [options] <host1> <host2>"
    echo "Options:"
    common_usage
    echo "      --eth1 <ifname>            Name of the IP interface to setup/use for RXE on host1 (default is $DEFAULT_IPPORT1)"
    echo "      --eth2 <ifname>            Name of the IP interface to setup/use for RXE on host2 (default is $DEFAULT_IPPORT2)"
}

transport_parse_arg(){
    case $1 in
	--eth1)
	    IPPORT1=$2
	    return 2
	    ;;
	--eth2)
	    IPPORT2=$2
	    return 2
	    ;;
	*)
	    return 0
	    ;;
    esac
}

init_suite "$@"

#########################
#
# Phase 0: State cleanup
#
#########################
run_phase 0 run_phase_cleanup "State Cleanup"

#########################
#
# Interface setup
#
#########################
srdma_setup_ports rxe

#########################
#
# Phase 1: Fabric init
#
#########################
run_phase 1 run_phase_fabric_init_srdma "Fabric init"

#########################
#
# Phase 5: NFSoRDMA
#
#########################
run_phase 5 run_phase_nfs "NFSoRDMA"

#########################
#
# Phase 7: RDMA/Verbs
#
#########################
run_phase 7 "run_phase_verbs 0 '-s 1024'" "RDMA/Verbs"

#########################
#
# Phase 8: MPI
#
#########################
run_phase 8 "run_phase_mpi 'mpich mvapich2 openmpi3 openmpi4 openmpi'" "MPI"

#########################
#
# Phase 10: NVMEoF
#
#########################
run_phase 10 run_phase_nvme "nvme"
