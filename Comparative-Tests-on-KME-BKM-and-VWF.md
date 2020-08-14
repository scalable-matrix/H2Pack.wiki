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

Test point sets: uniformly and randomly distributed points in a 3D scaled cube with the same point density

Prescribed QR relative error tolerance: 1e-6

Report H2-build and H2-matvec timings (in seconds)

Running mode: JIT

Test kernel: Gaussian

Test implementations:

* no vectorization ("no-vec")
* ICC automatic vectorization ("auto-vec")
* manual vectorization by VWF ("wrap-vec")

|           | Number of Points | 100,000 | 200,000 | 400,000 |
| --------- | ---------------- | ------: | ------: | ------: |
| H2-build  | KME no-vec       |         |         |         |
|           | KME auto-vec     |         |         |         |
|           | KME wrap-vec     |         |         |         |
| H2-matvec | KME no-vec       |         |         |         |
|           | KME auto-vec     |         |         |         |
|           | KME wrap-vec     |         |         |         |
|           | BKM no-vec       |         |         |         |
|           | BKM auto-vec     |         |         |         |
|           | BKM wrap-vec     |         |         |         |

