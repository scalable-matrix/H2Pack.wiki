> Can I use GPU / MPI to accelerate H2Pack?

For the moment, no. In the future, probably yes. Write us an email and let us know if you really want to use a GPU and/or MPI version of H2Pack. 



> Can I use H2Pack on an IBM Power machine / an ARM machine?

We have tested using H2Pack on ARMv8 machines. However, the performance is relatively poor since we have not implemented vector wrapper functions
ARM / Power machines. If your `power_intrin_wrapper.h` or `arm_intrin_wrapper.h` works well, we are happy to merge it into H2Pack!

