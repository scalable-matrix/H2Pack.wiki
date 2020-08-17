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

Running mode: JIT

Report H2-construction and H2-matvec timings (in seconds), and H2 representation storage size (in MB)

## Coulomb Kernel

[[images/linscale_Coulomb.png]]

## Gaussian Kernel with l=0.1

[[images/linscale_Gaussian.png]]

## Stokes Kernel

[[images/linscale_Stokes.png]]


These test results show that H2Pack has linear scaling H2-construction time, H2-matvec time, and H2 representation storage size. 