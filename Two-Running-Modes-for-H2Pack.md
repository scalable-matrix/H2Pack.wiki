H2Pack has two different running modes of ![](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix construction, ![](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-vector multiplication, and ![](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-matrix multiplication: 
* Ahead-of-time (AOT) mode
* Just-in-time (JIT) mode

These two modes provide trade-offs between storage, computation, and communication, and can be adaptively used to obtain the optimal performance for different computing platforms and different kernel functions. 

### Some Mathematics
In an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation of kernel matrix ![img](https://latex.codecogs.com/svg.latex?K(X,X)), there are two components that simply kernel matrix blocks
* inadmissible dense blocks ![](https://latex.codecogs.com/svg.latex?D_{ij}=K(X_i,X_j)) for adjacent or identical point clusters ![img](https://latex.codecogs.com/svg.latex?X_i,%20X_j) in the leaf level
* intermediate blocks ![](https://latex.codecogs.com/svg.latex?B_{ij}=K(X_i^\text{id},X_j^\text{id})) for the low-rank approximation of admissible blocks ![](https://latex.codecogs.com/svg.latex?K(X_i,X_j)\approx%20U_iK(X_i^\text{id},X_j^\text{id})U_j^T)  

where all these kernel blocks can be easily computed using the kernel function and the corresponding point. 

### How two modes work
In AOT mode, these ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) are precomputed and stored in memory during ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix construction. 
In JIT mode, these blocks are constructed temporarily in ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-vector and  ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-matrix multiplications, and are discarded after usage. 

### Respective advantages of the two modes
The AOT mode is designed to avoid redundant calculation when the kernel function evaluation is expensive. 
For example, kernel functions with transcendental arithmetic, e.g., exponential and logarithmic functions, 
have much higher evaluation cost than those without transcendental arithmetic. 
In this case, using AOT mode might be more efficient than using JIT mode.
On the other hand, the AOT mode needs to fetch the precomputed kernel blocks from memory during multiplications, 
and thus takes significantly more communication cost than the JIT mode. 

The JIT mode is designed to reduce the storage cost of an ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix representation.
The size of all ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks usually can usually be 10 to 100 times larger than the remaining ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix components. By not storing ![](https://latex.codecogs.com/svg.latex?B_{i,%20j}) and  ![](https://latex.codecogs.com/svg.latex?D_{i,%20j}) blocks, H2Pack in the JIT mode can handle much larger kernel matrices. 
In some cases with fast CPUs, the runtime for computing these kernel blocks in the JIT mode can actually be cheaper than the runtime for fethcing these blocks from memory in the AOT mode, leading to a faster multiplication in the JIT mode. 

In general, the performance of ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-vector and ![img](https://latex.codecogs.com/svg.latex?%5Cmathcal%7BH%7D%5E2) matrix-matrix multiplications in the AOT/JIT mode depend on: 

* The complexity of kernel function
* The implementation of kernel function
* The code optimization ability of compiler
* The performance of CPU and memory system

Please read [Benchmarks On a Desktop](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Desktop) and [Benchmarks On a Server](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Server) for more performance test results. 

