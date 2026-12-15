# HPC Testing

A test framework for validating High-Performance Computing (HPC) and Remote Direct Memory Access (RDMA) network fabrics across SUSE Linux distributions.

## Language

**Transport**:
The physical or software network communication fabric under test (such as InfiniBand, Soft-RoCE, or Soft-iWARP).
_Avoid_: driver, device type, network protocol

**Fabric**:
The interconnected network of Host Channel Adapters (HCAs), ports, and switches connecting the test hosts.
_Avoid_: cluster network, interconnect topology

**Phase**:
A distinct, sequential milestone within a test run responsible for verifying a specific subsystem or protocol layer.
_Avoid_: stage, step, test group

**Flavor**:
A specific build or distribution variant of an MPI implementation (such as OpenMPI 4, MPICH, or MVAPICH2).
_Avoid_: MPI version, package variant

**Soft-RDMA**:
A software emulation of RDMA over standard Ethernet hardware (specifically Soft-RoCE/RXE or Soft-iWARP/SIW).
_Avoid_: software fabric, virtual RDMA
