%% Raw data
ccl_threads    = [    1,     2,    4,    8,   12,   24];
ccl_cpu_freq   = [  3.5,   3.5,  3.3,  3.0,  2.6,  2.6];
ccl_aot_build  = [26.05, 14.01, 7.31, 4.13, 3.34, 1.92];
ccl_aot_matvec = [ 4.62,  2.37, 1.25, 0.73, 0.56, 0.33];
ccl_jit_build  = [12.56,  6.47, 3.47, 1.95, 1.47, 0.92];
ccl_jit_matvec = [ 3.68,  1.95, 1.05, 0.60, 0.46, 0.28];
ccl_jit_matvec_proj = ccl_jit_matvec ./ ccl_cpu_freq(1) .* ccl_cpu_freq;

%% Plot curves
fig = figure('DefaultAxesFontSize', 12);
set(fig, 'position', [10, 10, 700, 600]);

loglog(ccl_threads, ccl_aot_build,  'r-o', 'LineWidth', 1, 'MarkerSize', 10);
hold on;
loglog(ccl_threads, ccl_aot_matvec, 'r-*', 'LineWidth', 1, 'MarkerSize', 10);
loglog(ccl_threads, ccl_jit_build,  'b-o', 'LineWidth', 1, 'MarkerSize', 10);
loglog(ccl_threads, ccl_jit_matvec, 'b-*', 'LineWidth', 1, 'MarkerSize', 10);
loglog(ccl_threads, ccl_jit_matvec_proj, '--*', 'color', [0.4, 0.4, 1.0], 'LineWidth', 1, 'MarkerSize', 10);
grid on;
xlabel('Number of cores');
ylabel('Seconds');
axis([0 25 0.2 30]);
ccl_xtick_labels = {'1', '2', '4', '8', '12', '24'};
% set(gca, 'xtick', ccl_threads, 'xticklabel', ccl_xtick_labels);
xticks(ccl_threads);
xticklabels(ccl_xtick_labels);
lgd1 = legend('AOT build', 'AOT matvec', 'JIT build', 'JIT matvec', 'JIT matvec projected');
% lgd1.FontSize = 13;

fig = gcf;
fig.PaperPositionMode = 'auto';
fig_pos = fig.PaperPosition;
fig.PaperSize = [fig_pos(3) fig_pos(4)];
