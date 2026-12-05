%% run_TTS3_sim.m - simulate the three-tank system with your controller and plot the result
% 1) Build your controller in controller.slx. It receives the measured levels
%    (state) and the reference, and must output the absolute inputs [p1; p2; k13; k32].
% 2) Define the workspace variables your blocks use (for example K and u_ss).
% 3) Run this script.
% Order of the levels everywhere: [h1; h2; h3] = [left; right; middle] tank.

out = sim('TTS3_sim');

t  = out.log_h.Time;
h  = squeeze(out.log_h.Data);  if size(h, 1) ~= numel(t), h = h'; end   % true levels [mm]
u  = squeeze(out.log_u.Data);  if size(u, 1) ~= numel(t), u = u'; end   % inputs [p1 p2 k13 k32]
z  = squeeze(out.log_z.Data);  if size(z, 1) ~= numel(t), z = z'; end   % valve openings [z13 z32]
href = [250 200 170];                                                     % reference [mm]
if all(u(:) == 0)
    warning('controller.slx outputs only zeros: replace the zero constant in controller.slx by your controller.');
end

figure('Name', 'TTS3_sim');
subplot(3, 1, 1);
plot(t, h, 'LineWidth', 1.2); hold on; yline(href, ':k');
ylabel('level (mm)'); legend('h_1 left', 'h_2 right', 'h_3 middle', 'Location', 'southeast'); grid on

subplot(3, 1, 2);
plot(t, u(:, 1:2), 'LineWidth', 1.2); hold on; plot(t, u(:, 3:4), '--', 'LineWidth', 1.2);
ylabel('controller output'); legend('p_1', 'p_2', 'k_{13}', 'k_{32}', 'Location', 'northeast'); grid on

subplot(3, 1, 3);
plot(t, z, 'LineWidth', 1.2);
ylabel('valve opening'); xlabel('t (s)'); ylim([0 1]);
legend('z_{13} (left-middle)', 'z_{32} (middle-right)', 'Location', 'northeast'); grid on

e = vecnorm(h - href, 2, 2);                       % distance to the reference [mm]
for bound = [100 20]
    k = find(e >= bound, 1, 'last');
    if isempty(k),          fprintf('||h - h*|| < %d mm during the whole run\n', bound);
    elseif k == numel(t),   fprintf('||h - h*|| < %d mm is not reached\n', bound);
    else,                   fprintf('||h - h*|| < %d mm from t = %.1f s\n', bound, t(k + 1));
    end
end
