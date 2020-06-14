## Installing H2Pack

To compile H2Pack, you need:

* A x86-64 processor with AVX instruction set or later (most x86 CPUs after 2010)
* A C compiler that supports GNU C99 standard and OpenMP 3.0 (most C compilers after 2015)
* A BLAS library and A LAPACK library (most HPC systems provides them)

We have tested the following combinations:

| Processor                          | Operating System     | Compiler   | BLAS Library   | LAPACK Library |
| ---------------------------------- | -------------------- | ---------- | -------------- | -------------- |
| Intel Xeon Platinum 8160 (AVX-512) | CentOS 7.6           | ICC 18.0.4 | MKL 18.0.4     | MKL 18.0.4     |
| Intel Xeon Gold 6226 (AVX-512)     | RHEL 7.6             | ICC 19.0.5 | MKL 19.0.5     | MKL 19.0.5     |
| Intel Core i5-4570S (AVX2)         | Ubuntu 18.04 LTS     | ICC 19.1.1 | MKL 19.1.1     | MKL 19.1.1     |
| Intel Xeon E5-1620 (AVX)           | Ubuntu 18.04 LTS     | GCC 7.5.0  | OpenBLAS 0.3.8 | LAPACK 3.9.0   |
| Intel Core i7-8550U (AVX2)         | WSL Ubuntu 18.04 LTS | GCC 7.4.0  | OpenBLAS 0.3.8 | LAPACK 3.9.0   |
| Intel Core i5-7300U (AVX2)         | macOS 10.15.4        | GCC 9.2.0  | OpenBLAS 0.3.8 | LAPACK 3.9.0   |
| AMD Threadripper 2950X (AVX2)      | Ubuntu 18.04.4 LTS   | GCC 7.5.0  | OpenBLAS 0.3.8 | LAPACK 3.9.0   |

Using Intel Parallel Studio (ICC and MKL) usually gives you the best performance. If you don't have or do not wish to use MKL, we recommend you to compiler OpenBLAS, and OpenBLAS can automatically compile the latest version of LAPACK for you. Once you get your compiler, BLAS library, and LAPACK library ready, we can start compiling H2Pack. 

Assume that your working directory is `$WORKDIR`. First, clone H2Pack to your computer:

```shell
cd $WORKDIR
git clone https://github.com/huanghua1994/H2Pack.git
cd H2Pack/src
```

Then, modify the Makefile in `H2Pack/src` according to your compiler, BLAS library, and LAPACK library:

* If you are using ICC + MKL, you don't need to modify anything, the default configuration is targeting ICC + MKL.
* If you are using OpenBLAS + LAPACK, you need to change the following options in Makefile:
  * `USE_MKL = 0`, notice: no extra blank after 0;
  * `USE_OPENBLAS = 1`, notice: no extra blank after 1;
  * `OPENBLAS_INSTALL_DIR = <Path to your OpenBLAS install directory>` ;
  * `CC = gcc` (if you have ICC, you probably have MKL) . 
* If you are using other compilers and/or BLAS library and/or LAPACK library, we assume that you are an experienced *nix user and know how to modify the Makefile. 

Finally, just run `make -j` to compile H2Pack. A static linking library file `libH2Pack.a` and a dynamic linking library file `libH2Pack.so` are now available. 

