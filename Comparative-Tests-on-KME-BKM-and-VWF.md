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

Test point sets: uniformly and randomly distributed points in a 3D unit ball

Prescribed QR relative error tolerance: 1e-6

Report H2-build and H2-matvec timings (in seconds)

Running mode: JIT

Test kernel: Gaussian

Test kernel implementations:

* no vectorization ("no-vec")
* ICC automatic vectorization ("auto-vec")
* manual vectorization by VWF ("wrap-vec")

|           | Number of Points | 100,000 | 400,000 | 1,600,000 |
| --------- | ---------------- | ------: | ------: | --------: |
| H2-build  | KME no-vec       |   0.022 |   0.083 |     0.440 |
|           | KME auto-vec     |   0.020 |   0.092 |     0.448 |
|           | KME wrap-vec     |   0.023 |   0.084 |     0.442 |
| H2-matvec | KME no-vec       |   0.120 |   0.313 |     0.745 |
|           | KME auto-vec     |   0.038 |   0.101 |     0.260 |
|           | KME wrap-vec     |   0.028 |   0.081 |     0.233 |
|           | BKM no-vec       |   0.161 |   0.369 |     0.908 |
|           | BKM auto-vec     |   0.031 |   0.091 |     0.265 |
|           | BKM wrap-vec     |   0.020 |   0.056 |     0.156 |

* The time consumption of H2-construction in JIT mode is dominated by column-pivoted QR, it only gains minor performance improvement from vectorization
* Both automatic and manual vectorization of KME and BKM functions can lead to 300% - 400% speedup in H2-matvec, with manual vectorization being 20% - 50% faster than the automatic vectorization