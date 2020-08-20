In practice, it is much more efficient by applying ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul to multiply multiple vectors in one call than applying ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in multiple calls. 
Below, we demonstrate the efficiency difference between ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec for multiplying various numbers of vectors. 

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
* Point sets: 400,000 uniformly and randomly distributed points in a 3D scaled cube

* Relative error threshold: 1e-6

* Running mode: JIT and AOT

* ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec timings in seconds,

* Tested kernel: 3D Gaussian ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\exp(-l%20r^2)) with ![](https://latex.codecogs.com/svg.latex?l=0.1)

## Numerical Results
[[images/matmul_cmp.png]]