## Efficiency Benchmarks on A Desktop

Results listed in this page are obtained on a desktop:

* Intel Core i5-4570S (4 cores / 4 threads, AVX2), 8GB DDR3 1333 MHz memory
* Ubuntu 18.04.4 LTS x64, kernel 5.3.0-59-generic
* Intel Parallel Studio XE 2020.1.217 (ICC 19.1.1), GCC 7.5.0, OpenBLAS 0.3.10

Test settings:

* Point set of size ![](https://latex.codecogs.com/svg.latex?N): uniformly and randomly distributed inside a cube of edge length ![](https://latex.codecogs.com/svg.latex?N^{1/3})
* Relative error threshold: 1e-6
* Timing unit: seconds
* ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-matrix multiplications: 8 vectors



### 3D Coulomb kernel

**H2 Construction**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.057 |         0.026 |         0.072 |         0.041 |
|            20000 |         0.153 |         0.069 |         0.151 |         0.067 |
|            40000 |         0.408 |         0.202 |         0.409 |         0.204 |
|            80000 |         0.815 |         0.378 |         0.764 |         0.377 |
|           160000 |         1.600 |         0.702 |         1.579 |         0.715 |

**H2 matvec**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.015 |         0.012 |         0.015 |         0.012 |
|            20000 |         0.038 |         0.032 |         0.038 |         0.031 |
|            40000 |         0.097 |         0.080 |         0.095 |         0.080 |
|            80000 |         0.194 |         0.155 |         0.189 |         0.154 |
|           160000 |         0.431 |         0.350 |         0.417 |         0.346 |

**H2 matmul**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.038 |         0.043 |         0.030 |         0.031 |
|            20000 |         0.137 |         0.109 |         0.100 |         0.082 |
|            40000 |         0.243 |         0.279 |         0.194 |         0.198 |
|            80000 |         0.487 |         0.542 |         0.398 |         0.388 |
|           160000 |         1.267 |         1.151 |         1.032 |         0.872 |

### 3D Matern 3/2 kernel

Parameter ![](https://latex.codecogs.com/svg.latex?l=1). N = 160000 is not tested since AOT mode requires more than 8GB memory.

**H2 Construction**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.169 |         0.080 |         0.180 |         0.101 |
|            20000 |         0.621 |         0.340 |         0.613 |         0.353 |
|            40000 |         2.519 |         1.830 |         2.572 |         2.057 |
|            80000 |         7.541 |         6.567 |        10.352 |         9.328 |

**H2 matvec**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.025 |         0.061 |         0.025 |         0.054 |
|            20000 |         0.078 |         0.184 |         0.076 |         0.167 |
|            40000 |         0.199 |         0.489 |         0.203 |         0.427 |
|            80000 |         0.446 |         1.089 |         0.450 |         0.966 |

**H2 matmul**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.067 |         0.150 |         0.052 |         0.159 |
|            20000 |         0.243 |         0.444 |         0.181 |         0.369 |
|            40000 |         0.577 |         1.198 |         0.487 |         0.941 |
|            80000 |         1.299 |         2.564 |         1.273 |         2.092 |

### 3D RPY kernel

Parameter  ![](https://latex.codecogs.com/svg.latex?\eta=1). For N=40000, AOT mode requires more than 8GB memory.

**H2 Construction**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.882 |         0.546 |         0.859 |         0.566 |
|            20000 |         3.033 |         2.038 |         2.951 |         2.031 |
|            40000 |             - |         6.705 |             - |         6.845 |

**H2 matvec**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.130 |         0.068 |         0.122 |         0.069 |
|            20000 |         0.317 |         0.176 |         0.308 |         0.182 |
|            40000 |             - |         0.485 |             - |         0.510 |

**H2 matmul**

| Number of Points | GCC, AOT mode | GCC, JIT mode | ICC, AOT mode | ICC, JIT mode |
| ---------------: | ------------: | ------------: | ------------: | ------------: |
|            10000 |         0.699 |         0.538 |         0.476 |         0.377 |
|            20000 |         1.099 |         1.260 |         0.874 |         0.831 |
|            40000 |             - |         3.564 |             - |         2.239 |