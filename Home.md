H2Pack is a high-performance, shared-memory library for constructing and applying ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representations for kernel matrices. 
Currently, H2Pack supports kernel matrices of form ![](https://latex.codecogs.com/svg.latex?K(X,X)) defined by a translationally-invariant, symmetric kernel function ![](https://latex.codecogs.com/svg.latex?K(x,y)) (e.g., Gaussian, Matern, Laplace, and Stokes kernels) and a point set ![](https://latex.codecogs.com/svg.latex?X) in low-dimensional space (e.g., 1D, 2D, and 3D).

H2Pack, written in C99, provides a C/C++ interface and an experimental Python interface. The Matlab prototype of H2Pack can be found in the [repo]().

**Main Functions:**

* ![](https://latex.codecogs.com/svg.latex?O(N)) complexity ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)  matrix representation construction for a kernel matrix using the proxy point method
* ![](https://latex.codecogs.com/svg.latex?O(N)) complexity ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)  matrix-vector multiplication
* ![](https://latex.codecogs.com/svg.latex?O(N)) complexity ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)  matrix-matrix  multiplication


**References**:

* _X. Xing and E. Chow, Interpolative decomposition via proxy points for kernel matrices, SIAM Journal on Matrix Analysis and Applications, 41(1), 221–243 (2020)_
* _H. Huang, X. Xing, and E. Chow, H2Pack: High-performance H2 matrix package for kernel matrices using the proxy point method, ACM Transactions on Mathematical Software, accepted (2020)_

**Additional Features:** 

H2Pack also provides functions for constructing and applying HSS matrix representations: 
 
* HSS matrix representation construction for a kernel matrix using the proxy point method 
* HSS matrix-vector multiplication
* General ULV decomposition of HSS matrix representation
* ULV Cholesky decomposition of SPD HSS matrix representation
* Direct solve of HSS matrix representation based on the ULV decomposition


## Getting Started

* [Installing H2Pack](https://github.com/huanghua1994/H2Pack/wiki/Installing-H2Pack)
* [Using H2Pack](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack)
* [Using and Writing Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-and-Writing-Kernel-Functions) 
* [Using H2Pack in Python](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack-in-Python)
* [Using H2Pack for HSS Computation](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack-for-HSS-Computation)

## Advanced Usage for Better Efficiency

* [Choosing the Running Mode (AOT/JIT)](https://github.com/huanghua1994/H2Pack/wiki/Choosing-the-Running-Mode)
* [Writing Bi-Kernel Matvec (BKM) Functions](https://github.com/huanghua1994/H2Pack/wiki/Writing-BKM-Functions)
* [Using Vector Wrapper Functions in Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-VWF-in-Kernel-Functions)


## Benchmarks

* [Accuracy Benchmarks on Various Kernels](https://github.com/huanghua1994/H2Pack/wiki/Accuracy-Benchmarks-on-Various-Kernels)
* [Efficiency Benchmarks On a Desktop](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Desktop)
* [Efficiency Benchmarks On a Server](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-on-A-Server)

## Last But Not Least

* [Can I ...](https://github.com/huanghua1994/H2Pack/wiki/Can-I)