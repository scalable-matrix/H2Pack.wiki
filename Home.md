H2Pack is a high-performance, shared-memory library for **linear-scaling matrix-vector multiplication of kernel matrices** based on their ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representations.

**Introduction**

Kernel matrices appear in many scientific computing and machine learning problems. Some typical examples are: 

* Nystrom discretization of an integral equation leads to a linear system associated with a kernel matrix. 
* Gaussian processes involves solving many kernel matrices defined by the covariance function and computing their log-determinants. 
* Long-range interactions between particles can usually be formulated as the product by a dense kernel matrix.

Non-compact kernels are common in practice and lead to dense kernel matrices.
The quadratic or larger complexities of matrix storage and arithmetics are the main bottleneck that restricts computations related to these kernel matrices to only moderate-sized problems.

For a large class of kernel matrices, H2Pack can efficiently and effectively represent them in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) format that has linear storage and matrix-vector multiplication costs at the sacrifice of an adjustable approximation error.
As a result, H2Pack could help scale many computations involving such dense matrices to much larger problems.


In practice, there are two major types of fast algorithms developed for kernel matrix operations: 

* Analytic methods, such as the fast multipole method (FMM), exploit analytic expansions of a kernel to accelerate the matrix-vector multiplication. These methods do not require much precomputation but only work for special kernel functions.

* Algebraic methods, such as ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) format, compress specific matrix blocks into low-rank form algebraically. 
These methods work for general kernel matrices but usually require expensive precomputation for matrix compression. 

H2Pack balances these two types of methods. 
It can construct an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation more efficiently than typical algebraic methods, while working for a more general class of kernel matrices than analytic methods. 
