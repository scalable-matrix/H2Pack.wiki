H2Pack works for any translationally-invariant, symmetric kernel functions in low-dimensional spaces. Here we demonstrate the accuracy of H2Pack in matrix-vector multiplications for many common kernel functions used in practice. 

**Hardware and software configurations:**

* 2 * Intel Xeon Gold 6226 CPU @ 2.7GHz (2 * 12 cores, 2 * 12 * 2 threads, hyperthreading disabled)
* 6 * 32 GB DDR4 memory
* Red Had Enterprise Linux 7.6 (kernel 3.10.0-957.12.1.el7)
* Intel Parallel Studio Cluster version 2019.5
* ICC optimization flags: -O3 -xHost
* OpenMP environment variables 
    * OMP_NUM_THREADS=24 
    * OMP_PLACES=cores 
    * OMP_PROC_BIND=close

**Test setting**

* Point sets: 

  * **ball**: 400,000 uniformly and randomly distributed points in a 3D unit ball (radius = 1)
  * **sphere**: 400,000 uniformly and randomly distributed points on a 3D unit ball sphere (radius = 1)

* Relative error threshold: 1e-3, 1e-6, and 1e-9

* Running mode: JIT

* Multiplicand vectors have entries randomly generated between [-1, 1]. 

* The reported relative error of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec is estimated by comparing 20000 entries of the multiplication result with the direct product


## Numerical Results

### 3D Coulomb and Stokes kernels

|         | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| ------: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| Coulomb |    1.78e-4 |    2.79e-7 |    1.37e-9 |      1.42e-4 |      1.43e-7 |     1.91e-10 |
|  Stokes |    7.93e-4 |    9.04e-7 |    2.98e-9 |      2.36e-4 |      1.70e-7 |     1.16e-10 |

### 3D Gaussian kernel

![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\exp(-l%20r^2)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter

|        | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| -----: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| l=0.01 |    9.82e-4 |    3.69e-7 |   4.47e-10 |      8.43e-4 |      4.68e-6 |      3.81e-9 |
|  l=0.1 |    2.88e-4 |    2.54e-6 |    3.40e-9 |      1.54e-3 |      1.24e-6 |    *7.95e-9* |
|    l=1 |    9.10e-4 |    3.16e-6 |  *1.56e-8* |      8.73e-4 |      1.22e-6 |    *6.94e-9* |
|   l=10 |    1.57e-3 |    3.17e-6 |  *5.26e-9* |      7.04e-4 |    *5.53e-6* |    *9.03e-9* |
|  l=100 |    6.14e-4 |    6.81e-7 |    1.81e-9 |      6.46e-4 |      9.41e-7 |      1.20e-9 |

###  3D Matern-3/2 kernel

![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20%20=%20(1%20+%20\sqrt{3}%20l%20%20r)%20\exp%20(-%20\sqrt{3}%20l%20%20r)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter

|        | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| -----: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| l=0.01 |    6.05e-5 |    1.27e-7 |   7.86e-10 |      7.27e-5 |      1.99e-6 |     4.24e-10 |
|  l=0.1 |    3.07e-4 |    1.85e-6 |    1.32e-9 |      5.94e-4 |      5.76e-7 |      2.03e-9 |
|    l=1 |    1.04e-3 |    2.12e-6 |    1.52e-9 |      3.02e-3 |      1.40e-6 |     8.01e-10 |
|   l=10 |    1.17e-3 |    1.24e-6 |   9.75e-10 |      1.30e-3 |      8.01e-7 |     7.62e-10 |
|  l=100 |    2.67e-7 |   1.25e-10 |   2.14e-14 |      8.13e-6 |      7.71e-9 |     5.47e-12 |

### 3D Multiquadric kernel

![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20(1%20+%20cr^2)^a), ![](https://latex.codecogs.com/svg.latex?c) and ![](https://latex.codecogs.com/svg.latex?a) are two scalar parameters

|                | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| :------------: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| a=0.5, c=1e-4  |    2.27e-5 |    1.32e-7 |   9.87e-11 |      3.12e-5 |      8.97e-7 |     5.18e-10 |
| a=0.5, c=1e-2  |    3.74e-4 |    7.91e-7 |    3.08e-9 |      5.24e-4 |      2.33e-6 |      1.49e-9 |
|  a=0.5, c=1e0  |    7.81e-3 |    2.13e-6 |  *8.31e-9* |      9.17e-4 |      2.94e-6 |    *6.64e-9* |
|  a=0.5, c=1e2  |    1.60e-3 |    1.39e-6 |    1.74e-9 |      1.40e-3 |      7.16e-7 |     4.23e-10 |
|  a=0.5, c=1e4  |    6.13e-4 |    1.92e-6 |  *3.82e-8* |      7.74e-4 |      5.33e-7 |    *2.57e-8* |

|                | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| :------------: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| a=-0.5, c=1e-4 |    9.94e-6 |    2.46e-6 |   3.66e-10 |      5.54e-6 |      1.82e-6 |     3.89e-10 |
| a=-0.5, c=1e-2 |    9.69e-4 |    2.48e-7 |   7.60e-10 |      1.13e-3 |      9.87e-7 |      2.96e-9 |
| a=-0.5, c=1e0  |    8.27e-4 |    2.45e-6 |  *1.17e-8* |      1.30e-3 |      1.42e-6 |    *9.03e-9* |
| a=-0.5, c=1e2  |    1.03e-3 |    1.41e-6 |    2.54e-9 |      1.75e-3 |      1.18e-6 |     2.10e-10 |
| a=-0.5, c=1e4  |    6.06e-4 |    2.40e-6 |    2.58e-9 |      3.43e-4 |      1.85e-7 |     3.22e-10 |

**Note:**
For certain kernel function and parameter combinations, e.g., 3D Guassian with l=1, the ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec has relative error about one order of magnitude larger than the prescribed relative error threshold 1e-9.
If needed, this accuracy degradation can be addressed by changing the parameters for the numerical proxy point selection scheme but with slightly slower proxy point selection. 
The default parameters are chosen to balance the trade-off between accuracy robustness and performance. These parameters are not discussed in this wiki, please contact us for more info. 
 