#!/bin/bash
# hpc-testing
# Copyright (C) 2022 SUSE LLC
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

DEFAULT_IPOIB_MODES="connected,datagram"
DEFAULT_UCX_AR="reset"

export IPOIB_MODES=${IPOIB_MODES:-$DEFAULT_IPOIB_MODES}
export UCX_AR=${UCX_AR:-$DEFAULT_UCX_AR}
export DO_MAD=1
export KMOD_RELOAD=0
# Unset global variables used later to describe HCA, ports and IPS
export IP1 IP2 IP6_1 IP6_2
export IPPORT1 IPPORT2
export GUID1 GUID2
export LID1 LID2
export HCA1 HCA2
export IBPORT1 IBPORT2
export SYSGUID1 SYSGUID2

source $(dirname $0)/helpers/common.sh
load_helpers $(dirname $0) "common" "ib"

usage(){
    echo "Usage: ${0} [options] <host1> <host2>"
    echo "Options:"
    common_usage
    echo "Interface configuration:"
    echo "      --hca1 <hca name>          Select this specific HCA on host1 (default is first active)"
    echo "      --hca2 <hca name>          Select this specific HCA on host2 (default is first active)"
    echo "      --ip1 <ip>                 IP for IPoIB on host1 (default is current address)"
    echo "      --ip2 <ip>                 IP for IPoIB on host2 (default is current address)"
    echo "      --ip6-1 <ipv6>             IPv6 for IPoIB on host1 (default is current address)"
    echo "      --ip6-2 <ipv6>             IPv6 for IPoIB on host2 (default is current address)"
    echo "Test flags:"
    echo "  -I, --ipoib <mode>[,<mode>...] Comma separated list of IPoIB mode to test (default is $DEFAULT_IPOIB_MODES)"
    echo "                                 Note that connected mode maybe auto disabled if the HW does not support it"
    echo "  -n, --no-mad                   Disable tests that requires MAD support. Needed for testing over SR-IOV"
    echo "  -k, --reload-kmods             Force a full kmod unload/reload. Should only be used when running"
    echo "                                 multiple tests consecutively"
    echo "      --ucx-ar <mode>            How to handle UCX adaptive routing (OOO QPs) which breaks"
    echo "                                 NVMe-oF/RDMA PI MR allocation until mlx5 is reloaded (default is $DEFAULT_UCX_AR)"
    echo "                                   reset: keep UCX defaults, reload kmods before the NVMe phase"
    echo "                                   off:   disable UCX AR for MPI tests (UCX_*_MLX5_AR_ENABLE=n)"
    echo "                                   keep:  do nothing"
}

transport_parse_arg(){
    case $1 in
	--hca1)
	    HCA1=$2
	    return 2
	    ;;
	--hca2)
	    HCA2=$2
	    return 2
	    ;;
	--ip1)
	    IP1=$2
	    return 2
	    ;;
	--ip2)
	    IP2=$2
	    return 2
	    ;;
	--ip6-1)
	    IP6_1=$2
	    return 2
	    ;;
	--ip6-2)
	    IP6_2=$2
	    return 2
	    ;;
	-I|--ipoib)
	    IPOIB_MODES=$2
	    return 2
	    ;;
	-n|--no-mad)
	    DO_MAD=0
	    return 1
	    ;;
        -k|--reload-kmods)
            KMOD_RELOAD=1
            return 1
            ;;
	--ucx-ar)
	    case $2 in
		reset|off|keep)
		    UCX_AR=$2
		    ;;
		*)
		    fatal_error "Invalid --ucx-ar mode '$2' (expected reset, off or keep)"
		    ;;
	    esac
	    shift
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
# Phase 1-0: Fabric init
# - Start daemons (opensm, rdma-ndd)
#
#########################
run_phase 1 run_phase_fabric_init_ib_1 "Fabric init (1/2)"

#########################
#
# Interface setup
# - Find an active HCA if none was requested
# - Extract HCA informations
# - Extract IPv4 and IPv6 addresses if needed
#
#########################
interface_setup

#########################
#
# Phase 1-2: Fabric init
# - SSH known key setup to as some tests will fail if
#   hosts do not know each other
# - Device status check
#
#########################
run_phase 1 run_phase_fabric_init_ib_2 "Fabric init (2/2)"

#########################
#
# Phase 2: IPoIB
#
#########################
run_phase 2 run_phase_ipoib "IPoIB"

#########################
#
# Phase 3: SM Failover
#
#########################
run_phase 3 run_phase_sm_failover "SM Failover"

#########################
#
# Phase 4: SRP
#
#########################
run_phase 4 run_phase_srp "SRP"

#########################
#
# Phase 5: NFSoRDMA
#
#########################
run_phase 5 run_phase_nfs "NFSoRDMA"

#########################
#
# Phase 6: DAPL
#
#########################
run_phase 6 run_phase_dapl "DAPL"

#########################
#
# Phase 7: RDMA/Verbs
#
#########################
run_phase 7 run_phase_verbs "RDMA/Verbs"

#########################
#
# Phase 8: MPI
#
#########################
run_phase 8 run_phase_mpi "MPI"

#########################
#
# Phase 9: libfabric
#
#########################
run_phase 9 run_phase_libfabric "libfabric"

#########################
#
# Phase 10: NVMEoF
#
#########################
run_phase 10 run_phase_nvme "nvme"
