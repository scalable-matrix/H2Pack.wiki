## Choosing the Running Mode (AOT/JIT)

H2Pack provides two running modes of ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-construction, ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matvec, and ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matmul: ahead-of-time (AOT) mode and just-in-time (JIT) mode. These two modes give flexibility in how to obtain performance on different computing platforms for different kernel functions. 

In the ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) representation of a kernel matrix, a numerically low-rank block is compressed as ![](https://latex.codecogs.com/svg.latex?K(X_i,%20X_j)%20\approx%20U_i%20B_{i,%20j}%20U_j^T). Since H2Pack uses interpolative decomposition (ID), all matrix elements in ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) are matrix elements in ![](https://latex.codecogs.com/svg.latex?K(X_i,%20X_j)). Therefore, these ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) blocks and those numerically full-rank blocks ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}%20=%20K(X_i,%20X_j)) are subsets of the original kernel matrix. AOT mode precomputes and stores all ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and  ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks in ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-construction. JIT mode only constructs ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and  ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks in  ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matvec and ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matmul, and discards any ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) or ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) block after using it. 

The AOT mode is designed to avoid redundant calculation when the cost of kernel function
evaluation is high. Kernel functions with transcendental arithmetic (e.g. exponent and logarithm) have much higher evaluation cost than those without transcendental arithmetic. In such cases, using AOT mode could be more efficient than using JIT mode.

The JIT mode is designed to reduce the storage cost of an ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix. The total size of all ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and  ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks is usually 10 to 100 times larger than that of other ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix components. For a given memory size, by not storing ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and  ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks, H2Pack in JIT mode can handle problems with far more points.

The performance of ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matvec and ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2)-matmul in AOT/JIT mode depend on:

* The complexity of kernel function;
* The implementation of kernel function;
* The code optimization ability of compiler;
* The performance of CPU and memory system.

Please read [Benchmarks On a Desktop](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Desktop) and [Benchmarks On a Server](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Server) for more performance test results. 

