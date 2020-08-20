Performance of H2Pack heavily relies on the implementation of the kernel evaluation functions, i.e., Kernel Matrix Evaluation (KME) function and Bi-Kernel Matvec (BKM) function. 
KME and BKM functions can be either manually vectorized using the provided Vector Wrapper Functions (VWF) or automatically vectorized by the C compiler. 

The following numerical experiments demonstrate how these different techniques could affect the performance of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction.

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
* Point sets: uniformly and randomly distributed points in a 3D unit ball

* Running mode: JIT

* Relative error threshold: 1e-6

* Timings in seconds of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec

* Tested kernel: 3D Gaussian ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\exp(-l%20r^2)) with ![](https://latex.codecogs.com/svg.latex?l=0.1)

* Tested kernel implementations:

  * no vectorization ("no-vec")
  * ICC automatic vectorization ("auto-vec")
  * manual vectorization by VWF ("wrap-vec")

## Numerical Results

|           | Number of Points | 100,000 | 400,000 | 1,600,000 |
| --------- | ---------------- | ------: | ------: | --------: |
| ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction  | KME no-vec       |   0.022 |   0.083 |     0.440 |
|           | KME auto-vec     |   0.020 |   0.092 |     0.448 |
|           | KME wrap-vec     |   0.023 |   0.084 |     0.442 |
| ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec| KME no-vec       |   0.120 |   0.313 |     0.745 |
|           | KME auto-vec     |   0.038 |   0.101 |     0.260 |
|           | KME wrap-vec     |   0.028 |   0.081 |     0.233 |
|           | BKM no-vec       |   0.161 |   0.369 |     0.908 |
|           | BKM auto-vec     |   0.031 |   0.091 |     0.265 |
|           | BKM wrap-vec     |   0.020 |   0.056 |     0.156 |

**Note:**  
* Computation in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction is dominated by the column-pivoted QR. It only gains minor performance improvement from vectorization of KME functions.
* Both automatic and manual vectorization of KME and BKM functions can lead to 300% - 400% speedup in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec, while manual vectorization being 20% - 50% faster than the automatic vectorization.