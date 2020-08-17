n_vec      = [2, 4, 8, 12, 16, 20, 24, 28, 32];
jit_matvec = [1.14, 2.42, 4.91, 7.40, 9.74, 11.99, 14.30, 16.89, 19.61];
jit_matmul = [1.56, 1.57, 1.61, 1.69, 1.71,  1.91,  1.94,  2.30,  2.27];
aot_matvec = [1.02, 1.83, 3.86, 5.97, 8.14, 9.42, 11.55, 13.28, 15.29];
aot_matmul = [1.95, 1.97, 2.06, 2.08, 2.10, 2.25,  2.34,  2.45,  2.47];

xtick_labels = {'2', '4', '8', '12', '16', '20', '24', '28', '32'};

fig = figure('DefaultAxesFontSize', 12);
set(fig, 'position', [10, 10, 900, 500]);

plot(n_vec, jit_matvec, 'b-*' ), hold on % jit was blue in other fig
plot(n_vec, jit_matmul, 'b--o'), hold on
plot(n_vec, aot_matvec, 'r-*' ), hold on
plot(n_vec, aot_matmul, 'r--o'), hold on
grid on, xlabel('Number of vectors'), ylabel('Time (seconds)'), hold on
legend('JIT matvec', 'JIT matmul', 'AOT matvec', 'AOT matmul'), hold on 
axis([0, 32, 0, 8]), xticks(n_vec), xticklabels(xtick_labels), hold off

fig.PaperPositionMode = 'auto';
fig_pos = fig.PaperPosition;
fig.PaperSize = [fig_pos(3) fig_pos(4)];
%print(fig, 'fig_matmul_cmp', '-dpdf');