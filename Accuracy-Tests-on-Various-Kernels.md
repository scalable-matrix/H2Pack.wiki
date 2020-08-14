Tests in this page were performed on a server with the following hardware and software configurations:

* 2 * Intel Xeon Gold 6226 CPU @ 2.7GHz (2 * 12 cores, 2 * 12 * 2 threads, hyperthreading disabled)
* 6 * 32 GB DDR4 memory
* Red Had Enterprise Linux 7.6 (kernel 3.10.0-957.12.1.el7)
* Intel Parallel Studio Cluster version 2019.5
* ICC optimization flags: -O3 -xHost
* OpenMP environment variables 
    * OMP_NUM_THREADS=24 
    * OMP_PLACES=cores 
    * OMP_PROC_BIND=close

Test point sets: 

* **ball**: 400,000 uniformly and randomly distributed points in a 3D unit ball (radius = 1)
* **sphere**: 400,000 uniformly and randomly distributed points on a 3D unit ball sphere (radius = 1)

Prescribed QR relative error tolerance: 1e-3, 1e-6, and 1e-9

Running mode: JIT

Report H2-matvec relative error

## Coulomb Kernel and Stokes Kernel

|         | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| ------: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| Coulomb |            |            |            |              |              |              |
|  Stokes |            |            |            |              |              |              |

## Gaussian Kernel

Kernel: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\exp(-l%20r^2)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter

|        | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| -----: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| l=0.01 |            |            |            |              |              |              |
|  l=0.1 |            |            |            |              |              |              |
|    l=1 |            |            |            |              |              |              |
|   l=10 |            |            |            |              |              |              |
|  l=100 |            |            |            |              |              |              |

## 3/2 Matern Kernel

Kernel: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20%20=%20(1%20+%20\sqrt{3}%20l%20%20r)%20\exp(-%20\sqrt{3}%20l%20%20r)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter

|        | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| -----: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| l=0.01 |            |            |            |              |              |              |
|  l=0.1 |            |            |            |              |              |              |
|    l=1 |            |            |            |              |              |              |
|   l=10 |            |            |            |              |              |              |
|  l=100 |            |            |            |              |              |              |

## Multiquadric Kernel

Kernel: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20(1%20+%20cr^2)^a), ![](https://latex.codecogs.com/svg.latex?c,%20a) are two scalar parameters

|                | ball, 1e-3 | ball, 1e-6 | ball, 1e-9 | sphere, 1e-3 | sphere, 1e-6 | sphere, 1e-9 |
| :------------: | ---------: | ---------: | ---------: | -----------: | -----------: | -----------: |
| a=0.5, c=1e-4  |            |            |            |              |              |              |
| a=0.5, c=1e-2  |            |            |            |              |              |              |
|  a=0.5, c=1e0  |            |            |            |              |              |              |
|  a=0.5, c=1e2  |            |            |            |              |              |              |
|  a=0.5, c=1e4  |            |            |            |              |              |              |
| a=-0.5, c=1e-4 |            |            |            |              |              |              |
| a=-0.5, c=1e-2 |            |            |            |              |              |              |
| a=-0.5, c=1e0  |            |            |            |              |              |              |
| a=-0.5, c=1e2  |            |            |            |              |              |              |
| a=-0.5, c=1e4  |            |            |            |              |              |              |

