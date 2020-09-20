> Can I use GPU / MPI to accelerate H2Pack?

For the moment, no. In the future, probably yes. Write us an email and let us know if you really want to use a GPU and/or MPI version of H2Pack. 



> Can I use H2Pack on an IBM Power machine / an ARM machine?

Yes, but it would need some extra work. You need to replace `x86_intrin_wrapper.h` with `power_intrin_wrapper.h` or `arm_intrin_wrapper.h`. If your `power_intrin_wrapper.h` or `arm_intrin_wrapper.h` works well, we are happy to merge it into H2Pack!

