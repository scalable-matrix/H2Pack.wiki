<!-- Note_Xin: 
     1. we can consider merge it into the desktop benchmark page and use the same set of tests 
     2. accuracy tests, scalability tests, and matvec-matmul tests can be split into three set
     3. maybe consider using the original KME/BKM/VWF results. 
--> 


## Benchmarks on A Server

Results listed in this page are obtained on a Skylake computing node:

* Intel Xeon Platinum 8160 * 2 (2 * 24 cores, 2 * 2 * 24 threads, AVX-512), 192 GB DDR4 memory
* CentOS 7.6 x64, kernel 3.10.0-957
* Intel Parallel Studio XE 2018.2 (ICC 18.0.2)

Test point sets:

* "sphere": random distribution on the 3D unit sphere (2D )
* "ball": random distribution in the 3D unit ball

Please read [our paper]() for detailed explanation and discussion about the test results listed in this page and for comparisons between H2Pack and fast multipole methods. 

### Accuracy tests

Relative error of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec for several kernel functions with different prescribed relative error thresholds for the ID approximation in  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction ("ID approx. relerr"). Each point set contains 1 million points.

| ID approx. relerr |        |    1e-2 |    1e-4 |    1e-6 |     1e-8 |    1e-10 |    1e-12 |
| ----------------: | -----: | ------: | ------: | ------: | -------: | -------: | -------: |
|        3D Laplace | sphere | 8.42e-4 | 3.68e-6 | 4.30e-8 | 6.35e-10 | 2.97e-11 | 9.20e-13 |
|                   |   ball | 8.21e-4 | 4.13e-6 | 4.54e-8 | 8.05e-10 | 4.27e-11 | 5.30e-13 |
|       3D Gaussian | sphere | 3.38e-3 | 1.89e-5 | 2.35e-7 |  4.25e-9 | 1.73e-11 | 2.38e-13 |
|                   |   ball | 3.57e-3 | 1.53e-5 | 1.46e-7 |  1.13e-9 | 1.09e-11 | 3.85e-12 |
|         3D Stokes | sphere | 1.26e-3 | 7.06e-6 | 6.02e-8 | 3.73e-10 | 2.46e-12 | 2.71e-12 |
|                   |   ball | 1.42e-3 | 7.72e-6 | 3.20e-7 |  2.61e-9 | 2.69e-11 | 2.76e-12 |

For all tested kernel functions and types of point set, the relative errors of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec are controlled by the prescribed threshold. 

### Strong scalability tests

For the strong scalability (fixed problem size) tests, we test the 3D Laplace kernel with a *ball* point set of size 200000 points and with 1e-6 prescribed relative error.  The figure below shows the timings of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction ("build") and  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec ("matvec") of H2Pack in AOT and JIT modes.

[[images/scaling.png]]

For both modes,  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction does not fully scale to all the cores. The reason is that the performance of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction is limited by memory bandwidth. Intel VTune reports that  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction uses more than 85% of available memory bandwidth. 

For AOT mode, its performance is also limited by memory bandwidth when using 24 and 48 cores. For JIT mode, its performance is affected by Intel CPU Turbo Boost technology: if only one core is active, this core runs at 3.5 GHz; if all cores are active, all the cores run at only 2.0 GHz. We also plot the projected runtime for  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in JIT mode assuming that all the cores always run at 3.5 GHz. The projected parallel efficiency of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in JIT mode is 98.3% and 72.5% when using 24 cores and 48 cores respectively (when using 48 cores, crossing the CPU sockets degrades the performance). 

### Performance improvements by BKM and vectorization

The table below shows the timing results (in seconds) of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction and  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in JIT mode using different implementations of KME and BKM functions for the 3D Gaussian kernel: no vectorization ("no-vec"), automatic vectorization by the Intel C compiler ("auto-vec"), and our manual vectorization by vector wrapper functions ("wrap-vec"). The prescribed matvec relative error is 1e-6. Both *ball* and *sphere* point sets are used. 

| Point set and number of points | ball, 1e5 | ball, 4e5 | ball, 1.6e6 | sphere, 1e5 | sphere, 4e5 | sphere, 1.6e6 |
| -----------------------------: | --------: | --------: | ----------: | ----------: | ----------: | ------------: |
|                       H2 build |           |           |             |             |             |               |
|                     KME no-vec |     0.046 |     0.142 |       0.583 |       0.051 |       0.127 |         0.400 |
|                   KME auto-vec |     0.045 |     0.131 |       0.574 |       0.049 |       0.123 |         0.396 |
|                   KME wrap-vec |     0.043 |     0.128 |       0.566 |       0.050 |       0.123 |         0.394 |
|                      H2 matvec |           |           |             |             |             |               |
|                     KME no-vec |     0.086 |     0.211 |       0.054 |       0.035 |       0.117 |         0.499 |
|                   KME auto-vec |     0.028 |     0.075 |       0.188 |       0.012 |       0.041 |         0.172 |
|                   KME wrap-vec |     0.018 |     0.057 |       0.146 |       0.008 |       0.035 |         0.119 |
|                     BKM no-vec |     0.092 |     0.264 |       0.735 |       0.040 |       0.138 |         0.586 |
|                   BKM auto-vec |     0.028 |     0.076 |       0.209 |       0.012 |       0.041 |         0.178 |
|                   BKM wrap-vec |     0.013 |     0.037 |       0.118 |       0.006 |       0.029 |         0.089 |

For  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction in JIT mode, its runtime is dominated by column-pivoted QR, and thus only gain minor performance improvements from vectorization.

We can see that both automatic and manual vectorization of KME and BKM functions can lead to 300%-400% speedup in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec, with the manual vectorization being 20%-50% faster than the automatic vectorization. Based on the manual vectorization, using BKM functions is 20%-35% faster than using KME functions. 

### Comparison between H2 matvec and H2 matmul

The following figure shows the timings of  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul to multiply different numbers of vectors in AOT and JIT modes. 3D Laplace kernel, a *ball* point set with 1.6 million points, and prescribed relative error 1e-6 are used. We can see that the runtime of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul increases much more slowly with the number of vectors compared to ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec. 

[[images/matmul.png]]

