H2Pack can read an H2 matrix from a pair of files, and similarly write an
H2 matrix to a pair of files.  This functionality can be used to exchange
H2 matrices between different H2 matrix packages. Below, the file storage
format is described.  *This is a proposed format and is subject to change.*

For the application interface and examples, see
[Using H2 Matrix File Storage](https://github.com/scalable-matrix/H2Pack/wiki/Using-H2-Matrix-File-Storage.md).

### Overview

An H2 matrix is stored in two files: the structure of the H2 matrix is
stored in a JavaScript Object Notation (JSON) file, and the H2 matrix
components are stored in a binary file. The JSON file contains the
metadata of the H2 matrix and is text-based and human-readable, while the
binary file stores the floating point values of the H2 matrix components.

Some H2 matrix packages may have special functionality and a third file
could be used to support this functionality. For example, a third JSON
file is used by H2Pack to store the coordinates of the points associated
with a kernel matrix, as well as other quantities.

The format described below is for general, nonsymmetric H2 matrices.
Some simplifications, also described below, are used for symmetric
H2 matrices.

### Data types

* Indices are 0-based
* 4-byte signed integer is used for integer data
* 8-byte floating point is used for floating point data

### Notation

An H2 matrix is composed of the following.

1. For H2 matrices specified by two sets of points (necessarily the case if the matrix is rectangular rather than square), then two partition trees are needed, one to partition the rows, and one to partition the columns of the matrix.  For matrices specified by a single set of points (necessarily the case if the matrix is symmetric), then a single partition tree for partitioning the rows is needed. The same partition tree is used for partitioning the columns in this case.

2. Basis matrices for matrix rows, specifically, *U<sub>i</sub>* for each leaf node *i* and *R<sub>i</sub>* for each nonleaf node *i*. The nested basis matrices *U<sub>i</sub>* for a nonleaf node *i* with children *i<sub>1</sub>, i<sub>2</sub>, ..., i<sub>s</sub>* are not explicitly formed and are defined as

   *U<sub>i</sub> = diag(U<sub>i<sub>1</sub></sub>, U<sub>i<sub>2</sub></sub>, ..., U<sub>i<sub>s</sub></sub>) R<sub>i</sub>*

3. Basis matrices for matrix columns, specifically, *V<sub>j</sub>* for each leaf node *j* and *S<sub>j</sub>* for each nonleaf node  *j*. The nested basis matrices *V<sub>j</sub>* for a nonleaf node  *j* with children *j<sub>1</sub>, j<sub>2</sub>, ..., j<sub>s</sub>* are not explicitly formed and are defined as

   *V<sub>j</sub> = diag(V<sub>j<sub>1</sub></sub>, V<sub>j<sub>2</sub></sub>, ..., V<sub>j<sub>s</sub></sub>) S<sub>j</sub>*

   For symmetric matrices, only the basis matrices for the rows need to
be stored.  The basis matrices for the columns are assumed to be the same.

4. Intermediate blocks *B<sub>ij</sub>* used in the approximations
   *U<sub>i</sub> B<sub>ij</sub> V<sub>j</sub><sup>T</sup>*
   to admissible blocks

5. Inadmissible blocks *D<sub>ij</sub>*


### Example

The figure below shows a symmetric H2 matrix with a 4 level binary partition tree.

[[images/partition.png]]

On the left is the partition tree for the rows (and columns) of the
matrix.  On the right is the H2 matrix. All the red blocks are inadmissible
blocks  *D<sub>ij</sub>* (e.g., *D<sub>8,9</sub>* in the figure). All the
green blocks are admissible blocks and are compressed in low-rank form
*A<sub>ij</sub> = U<sub>i</sub> B<sub>ij</sub> U<sub>j</sub><sup>T</sup>*
(e.g., *A<sub>3,5</sub>* in the figure).

In this example, all the stored components are:

1. basis matrices
*U<sub>10</sub>, U<sub>11</sub>,
 U<sub>12</sub>, U<sub>13</sub>,
 U<sub>14</sub>*, and
*R<sub>3</sub>, R<sub>4</sub>,
 R<sub>5</sub>, R<sub>6</sub>*
2. intermediate blocks
*B<sub>7,9</sub>,
 B<sub>7,10</sub>, B<sub>8,10</sub>,
 B<sub>9,11</sub>, B<sub>9,12</sub>,
 B<sub>10,12</sub>, B<sub>11,13</sub>,
 B<sub>11,14</sub>, B<sub>12,14</sub>* and
*B<sub>3,5</sub>, B<sub>3,6</sub>, B<sub>4,6</sub>*
3. inadmissible blocks
*D<sub>7,7</sub>, D<sub>8,8</sub>, ..., D<sub>14,14</sub>,* and
*D<sub>7,8</sub>, D<sub>8,9</sub>, ..., D<sub>13,14</sub>*

Note that blocks *D<sub>ij</sub>* and
*B<sub>ij</sub>* that are made redundant
by symmetry are not stored. Either one of a pair of blocks
that are symmetric with each other can be stored.


### Partially admissible blocks

Recall that an admissible block *A<sub>ij</sub>* is approximated in low-rank form as *U<sub>i</sub> B<sub>ij</sub> V<sub>j</sub><sup>T</sup>*.
The file format described here also allows the storage of *partially* admissible blocks *A<sub>ij</sub>* approximated as *B<sub>ij</sub> V<sub>j</sub><sup>T</sup>* or *U<sub>i</sub> B<sub>ij</sub>* where *B<sub>ij</sub>* is computed in a different way than *B<sub>ij</sub>* for admissible blocks.

Partially admissible blocks are a special subset of low-rank blocks in H2 matrix representations. Such blocks could appear when applying a nonsymmetric admissibility condition to specify which blocks are treated as low-rank. For example, when using the admissibility condition in FMM, there can be a block  *A<sub>ij</sub>* where box  *i*  is admissible to box  *j*  but not the other way around. In this case,  *A<sub>ij</sub>*  is approximated as *B<sub>ij</sub> V<sub>j</sub><sup>T</sup>* sharing the basis matrix *V<sub>j</sub>* with node *j* but not that with node *i*. (This approximation corresponds to the S2M->M2M->M2L operation in FMM).

If partially admissible blocks are not used, then all low-rank blocks in the H2 matrix are treated as typical admissible blocks. For more details, please refer to: H. Huang, X. Xing, and E. Chow, [H2Pack: High-performance H2 matrix package for kernel matrices using the proxy point method](https://www.cc.gatech.edu/~echow/pubs/h2pack.pdf), _ACM Transactions on Mathematical Software_, 47(1), Article 3 (2020).

Remark: H2Pack constructs H2 matrices with partially admissible blocks, depending on the geometry of the points. If you need H2Pack to output a file that does not contain partially admissible blocks, please contact the authors of H2Pack. (H2Pack can naturally read and use H2 matrices without partially admissible blocks.)


## A. Metadata JSON file

The metadata JSON file describes the structure of an H2 matrix. It has 18 JSON name/value pairs. In the following list, each bold word is the name of a name/value pair in the JSON file, and is followed by the description of its value(s) and requirements.

#### 1. nrow_matrix

Value: Number of rows in the H2 matrix.

Requirement: Positive integer.

#### 2. ncol_matrix

Value: Number of columns in the H2 matrix.

Requirement: Positive integer.

#### 3. is_symmetric

Value: Whether the H2 matrix is symmetric.

Requirement: 0 (nonsymmetric) or 1 (symmetric).

Note: If the H2 matrix is symmetric, only one partition tree and one
set of basis matrices U<sub>i</sub> and R<sub>i</sub> are stored.
Due to the symmetry *B<sub>ji</sub> = B<sub>ij</sub><sup>T</sup>*
and *D<sub>ji</sub> = D<sub>ji</sub><sup>T</sup>*, only one of the two
blocks that are symmetric with each other is stored. There is no specific
restriction on which one of the two will be stored.

#### 4. num_node_row

Value: Number of nodes in the partition tree for matrix rows.

Requirement: Positive integer.

#### 5. num_node_col

Value: Number of nodes in the partition tree for matrix columns.

Requirement: Positive integer.

#### 6. root_node_row

Value: Index of the root node in the partition tree for matrix rows.

Requirement: Non-negative integer, 0 <= `root_node_row` < `num_node_row`.

#### 7. root_node_col

Value: Index of the root node in the partition tree for matrix columns.

Requirement: Non-negative integer, 0 <= `root_node_col` < `num_node_col`.

#### 8. num_level_row

Value: Number of levels in the partition tree for matrix rows.

Requirement: Non-negative integer.

Note: The root node is on level 0, the children of the root is on level 1, and so on. The bottom level is indexed by`num_level_row-1`.

#### 9. num_level_col

Value: Number of levels in the partition tree for matrix columns.

Requirement: Non-negative integer.

#### 10. nodes_row

Value: JSON object array of size `num_node_row`. Each object has 6 name/value pairs describing a node in the partition tree for matrix rows. Each node is associated with a contiguous cluster of rows of the stored matrix.

1. **index**

   Value: Index of the node.

   Requirement: Non-negative integer, 0 <= `index` < `num_node`.

2. **level**

   Value: Level of the node.

   Requirement: Non-negative integer, 0 <= `level` < `num_level_row`.

3. **cluster_head**

   Value: Index of the first row in the row subset associated with the node.

   Requirement: Non-negative integer, 0 <= `cluster_head` <= `cluster_tail` < `nrow_matrix`.

4. **cluster_tail**

   Value: Index of the last row in the row subset associated with the node.

   Requirement: Non-negative integer, 0 <= `cluster_head` <= `cluster_tail` <= `nrow_matrix-1`.

5. **num_children**

   Value: Number of children of the node.

   Requirement: Non-negative integer, 0 <= `num_children`.

6. **children**

   Value: JSON integer array of size `num_children`, each integer is the index of a child node.

   Requirement: Non-negative integer, 0 <= `index` < `num_node_row`.

#### 11. nodes_col

Value: JSON object array of size `num_node_row`. Each object has the same 6 name/value pairs as `nodes_row` and specifies the partition tree for matrix columns. Each node is associated with a contiguous cluster of columns in the stored matrix.

Note: Not used if the H2 matrix is symmetric.

#### 12. basis_matrices_row

Value: JSON object array of size `num_node_row`. Each object has 3 name/value pairs describing the size information of the basis matrices
*U<sub>i</sub>* or *R<sub>i</sub>* associated with nodes in the partition tree for matrix rows.

1. **node**

   Value: Index of the node associated with this basis matrix.

   Requirement: Non-negative integer, 0 <= `node` < `num_node_row`.

2. **num_row**

   Value: Number of rows of the basis matrix.

   Requirement: Non-negative integer.

3. **num_col**

   Value: Number of columns of the basis matrix.

   Requirement: Non-negative integer. `num_col <= num_row`.

#### 13. basis_matrices_col

Value: JSON object array of size `num_node_col`. Each object has 3 name/value pairs describing the size information of the basis matrices
*V<sub>i</sub>* or *S<sub>i</sub>*
associated with nodes in the partition tree for matrix columns.

Note: Not used if the H2 matrix is symmetric.

#### 14. num_admissible_blocks

Value: Number of admissible blocks *B<sub>ij</sub>* stored.

Requirement: Non-negative integer.

Note: Blocks made redundant by symmetry are not counted.

#### 15. num_inadmissible_blocks

Value: Number of inadmissible blocks *D<sub>ij</sub>* stored.

Requirement: Non-negative integer.

Note: Blocks made redundant by symmetry are not counted.

#### 16. has_partial_adm_blocks

Value: Whether or not the stored matrix defines partially admissible blocks.

Requirement: 0 or 1.

#### 17. B_matrices

Value: JSON object array of size `num_admissible_blocks`. Each object has 5 name/value pairs describing the size information of the intermediate blocks *B<sub>ij</sub>* with all admissible node pairs.

1. **node_row**

   Value: Index of the row tree node that is associated with the rows of the *B<sub>ij</sub>* matrix.

   Requirement: Non-negative integer, 0 <= `node_row` < `num_node_row`.

2. **node_col**

   Value: Index of the column tree node that is associated with the columns of the *B<sub>ij</sub>* matrix.

   Requirement: Non-negative integer, 0 <= `node_col` < `num_node_col`.

3. **num_row**

   Value: Number of rows of the *B<sub>ij</sub>* matrix.

   Requirement: Non-negative integer.

4. **num_col**

   Value: Number of columns of the *B<sub>ij</sub>* matrix.

   Requirement: Non-negative integer.

5. **is_part_adm**

   Value: Whether this admissible node pair is defined to be partially admissible.

   Requirement: 0 or 1.


#### 18. D_matrices

Value: JSON object array of size `num_inadmissible_blocks`.  Each object has 4 name/value pairs describing the information of dense inadmissible blocks *D<sub>ij</sub>* with all inadmissible node pairs.

Note: For a symmetric H2 matrix, we require that the JSON file first stores the information of diagonal blocks *D<sub>ii</sub>*, and then stores the information of off-diagonal blocks *D<sub>ij</sub>*.

1. **node_row**

   Value: Index *i* of the row tree node that is associated with the rows of the *D<sub>ij</sub>* matrix.

   Requirement: Non-negative integer, 0 <= `node_row` < `num_node_row`.

2. **node_col**

   Value: Index $j$ of the row column node that is associated with the columns of the *D<sub>ij</sub>* matrix.

   Requirement: Non-negative integer, 0 <= `node_col` < `num_node_col`.

3. **num_row**

   Value: Number of rows of the *D<sub>ij</sub>* matrix.

   Requirement: Non-negative integer.

4. **num_col**

   Value: Number of columns of the *D<sub>ij</sub>* matrix.

   Requirement: Non-negative integer.



## B. Binary data file

The binary data file stores the numerical values in the basis matrices, the *B<sub>ij</sub>* matrices, and the *D<sub>ij</sub>* matrices. Little-endian is used. All matrix entries are stored in row-major order.

#### 1. Basis matrices for matrix rows

The first section of the binary file stores the basis matrices *U<sub>i</sub>* and *R<sub>i</sub>* for matrix rows. These basis matrices must be stored in the same order as stored in the JSON file (see A.12 `basis_matrices_row` above).

#### 2. Basis matrices for matrix columns

The next section of the binary file stores the basis matrices *V<sub>i</sub>* and *S<sub>i</sub>* for matrix columns. These basis matrices must be stored in the same order as stored in the JSON file (see A.13 `basis_matrices_col` above).

Note: If the H2 matrix is symmetric, these basis matrices for matrix columns are not stored.

#### 3. B matrices

The next section of the binary file stores the *B<sub>ij</sub>* matrices. The *B<sub>ij</sub>* matrices must be stored in the same order as stored in the JSON file (see A.17 above).

#### 4. D matrices

The last section of the binary file stores the *D<sub>ij</sub>* matrices. The *D<sub>ij</sub>* matrices must be stored in the same order as stored in the JSON file (see A.18 above).



## C. Optional auxiliary JSON file

An H2 matrix library can store additional information it provides, uses, or needs in an optional auxiliary JSON file. The following defines the auxiliary JSON file supported by H2Pack for symmetric kernel functions. The use of this file is optional and is only required to support additional functionality in H2Pack.

1. **dim_point**

   Value: Dimension of points.

   Requirement: Non-negative integer.

2. **dim_kernel**

   Value: Dimension of kernel function.

   Requirement: Non-negative integer, and `nrow_matrix`=`dim_point`*`dim_kernel`.

   Examples: The Gaussian kernel has dimension 1 and the Stokes kernel has dimension 3.

3. **num_point**

   Value: Number of points.

   Requirement: Non-negative integer.

4. **point_coordinate**

   Value:  JSON object array of size `num_point` x `dim_point` containing the coordinates of all the points.

   Requirement: Floating point numbers.

   Note: The first `dim_point` values are the coordinate of the first point, the second `dim_point` values are the coordinate of the second point, and so on.

5. **permutation_array**

   Value:  JSON object array of size `num_point` containing the
   permutation of `point_coordinate` to match the ordering
   of the rows and columns of the stored H2 matrix.

   Requirement: A permutation vector containing 0, 1, ..., `num_point-1`.

   Note: Input points are often permuted before constructing the
   H2 matrix, and the values in `cluster_head` (see A.10.3)
   and `cluster_tail` (see A.10.4) are based on the permuted
   coordinates. The i-th value in the point permutation array is the
   original point index of the i-th permuted point.

6. **skeleton_points**

   Value: JSON object array of size `num_node`. Each object has 3 name/value pairs below that contains the skeleton point set information associated with one node.

   - **node**

     Value: Index of the node for the skeleton points being specified.

     Requirement: Non-negative integer, 0 <= `node` < `num_node`.

   - **num_skeleton_point**

     Value: Number of skeleton points.

     Requirement: Non-negative integer.

   - **skeleton_point_indices**

     Value:  JSON integer array of size `num_skeleton_point`. Each integer is the index of a skeleton point.

     Requirement: these indices must be a subset of the point indices associated with the given node.
