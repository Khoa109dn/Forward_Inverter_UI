function varargout = main(action, data, extra)
% MAIN Chuong trinh tinh toan dong hoc & dong bo Simscape ABB IRB 1300 - 7/1.4
% - Chay 'main' trong Command Window: khoi tao q1..q6 va kiem tra ma tran T01..T06.
% - Goi tu GUI (he goc GUI voi Home = [0, 0, 0, 0, 0, 0]):
%     [T06, P_xyz]        = main('fk', q_gui)
%     [q_opt, T06_new]    = main('ik', P_xyz, q_gui_current)
%     [q_def, T06, P_xyz] = main('defaults')

    workDir = 'D:\do_an_ktrb\code';
    if exist(workDir, 'dir')
        cd(workDir);
    end

    %% CHE DO 1: CHAY TRUC TIEP TU COMMAND WINDOW (KIEM TRA CO BAN)
    if nargin == 0
        clc;
        fprintf('=== KHOI TAO & KIEM TRA DONG HOC ABB IRB 1300 - 7/1.4 ===\n\n');
        q_gui_init = [0, 0, 0, 0, 0, 0];
        sync_to_simulink(q_gui_init, true);

        [T06_home, r0_home, T_links] = fk_irb1300_matrices(gui_to_dh(q_gui_init));
        fprintf('1. Trang thai ban dau GUI q = [0, 0, 0, 0, 0, 0] deg (DH theta2 = 90 deg):\n');
        fprintf('   -> Toa do mat bich [X; Y; Z] = [%.2f; %.2f; %.2f] mm\n', r0_home);
        disp('   -> Ma tran 0T6 ban dau:');
        disp(round(T06_home, 4));

        q_dh_vd1 = [45, 45, 45, 45, 45, 45];
        [~, r0_vd1] = fk_irb1300_matrices(q_dh_vd1, [100; 200; 300]);
        fprintf('2. Kiem chung Vi du 1 (DH q = 45 deg, r6 = [100; 200; 300]):\n');
        fprintf('   -> Toa do 0r = [%.2f; %.2f; %.2f] mm\n', r0_vd1);

        [T06_vd1_flange, ~] = fk_irb1300_matrices(q_dh_vd1);
        q_ik_opt_gui = ik_irb1300_optimal(T06_vd1_flange, q_gui_init);
        fprintf('3. Giai IK toi uu tu 0T6 (tra ve goc GUI):\n');
        fprintf('   -> Nghiem toi uu (GUI): [%.2f, %.2f, %.2f, %.2f, %.2f, %.2f] deg\n', q_ik_opt_gui);
        varargout = {T06_home, T_links};
        return;
    end

    %% CHE DO 2: XU LY LENH TU GIAO DIEN GUI
    switch lower(action)
        case 'fk'
            q_gui = data(:)';
            q_dh  = gui_to_dh(q_gui);
            [T06, P_xyz] = fk_irb1300_matrices(q_dh);
            sync_to_simulink(q_gui, true);
            varargout = {T06, P_xyz(:)'};

        case 'ik'
            P_target = data(:);
            if nargin < 3 || isempty(extra)
                q_gui_curr = [0, 0, 0, 0, 0, 0];
            else
                q_gui_curr = extra(:)';
            end

            [T06_curr, ~] = fk_irb1300_matrices(gui_to_dh(q_gui_curr));
            T_des = [T06_curr(1:3, 1:3), P_target; 0, 0, 0, 1];

            q_gui_opt = ik_irb1300_optimal(T_des, q_gui_curr);
            [T06_new, ~] = fk_irb1300_matrices(gui_to_dh(q_gui_opt));
            varargout = {q_gui_opt, T06_new};

        case 'defaults'
            q_gui_def = [0, 0, 0, 0, 0, 0];
            [T06, P_xyz] = fk_irb1300_matrices(gui_to_dh(q_gui_def));
            sync_to_simulink(q_gui_def, true);
            varargout = {q_gui_def, T06, P_xyz(:)'};
    end
end

%% ========================================================================
%  QUY DOI GIUA GOC HIEN THI GUI (HOME = 0) VA GOC BANG DH (THETA2 HOME = 90)
%  ========================================================================
function q_dh = gui_to_dh(q_gui)
    q_dh = q_gui + [0, 90, 0, 0, 0, 0];
end

function q_gui = dh_to_gui(q_dh)
    q_gui = q_dh - [0, 90, 0, 0, 0, 0];
end

%% ========================================================================
%  1. DONG HOC THUAN: TINH TUNG MA TRAN 0T1 -> 5T6 VA 0T6 THEO TAI LIEU
%  ========================================================================
function [T06, r0, T_individual, joint_pts] = fk_irb1300_matrices(theta_dh_deg, r6)
    if nargin < 2 || isempty(r6)
        r6 = [0; 0; 0];
    end
    r6 = r6(:);

    th1 = theta_dh_deg(1); th2 = theta_dh_deg(2); th3 = theta_dh_deg(3);
    th4 = theta_dh_deg(4); th5 = theta_dh_deg(5); th6 = theta_dh_deg(6);

    T01 = [ cosd(th1),  0,  sind(th1), 150*cosd(th1);
            sind(th1),  0, -cosd(th1), 150*sind(th1);
                    0,  1,          0,           544;
                    0,  0,          0,             1 ];

    T12 = [ cosd(th2), -sind(th2), 0, 575*cosd(th2);
            sind(th2),  cosd(th2), 0, 575*sind(th2);
                    0,          0, 1,             0;
                    0,          0, 0,             1 ];

    T23 = [ cosd(th3), 0,  sind(th3), 40*cosd(th3);
            sind(th3), 0, -cosd(th3), 40*sind(th3);
                    0, 1,          0,            0;
                    0, 0,          0,            1 ];

    T34 = [ cosd(th4), 0, -sind(th4),   0;
            sind(th4), 0,  cosd(th4),   0;
                    0, -1,         0, 675;
                    0,  0,         0,   1 ];

    T45 = [ cosd(th5), 0,  sind(th5), 0;
            sind(th5), 0, -cosd(th5), 0;
                    0, 1,          0, 0;
                    0, 0,          0, 1 ];

    T56 = [ cosd(th6), -sind(th6), 0,    0;
            sind(th6),  cosd(th6), 0,    0;
                    0,          0, 1, 98.5;
                    0,          0, 0,    1 ];

    T02 = T01 * T12;
    T04 = T02 * T23 * T34;
    T06 = T04 * T45 * T56;

    T_individual = {T01, T12, T23, T34, T45, T56};
    joint_pts = [T01(1:3,4), T02(1:3,4), T04(1:3,4), T06(1:3,4)];

    r0_h = T06 * [r6; 1];
    r0 = r0_h(1:3);
end

%% ========================================================================
%  2. DONG HOC NGUOC TOI UU: CHONG VA CHAM & CHON NGHIEM GAN NHAT
%  ========================================================================
function q_gui_best = ik_irb1300_optimal(T06, q_gui_curr)
    d1 = 544; a1 = 150; a2 = 575;
    a3 = 40;  d4 = 675; d6 = 98.5;

    q_gui_min = [-180, -155, -69, -230, -130, -400];
    q_gui_max = [ 180,   95, 210,  230,  130,  400];

    q_dh_curr = gui_to_dh(q_gui_curr);

    r11 = T06(1,1); r12 = T06(1,2); r13 = T06(1,3); Px = T06(1,4);
    r21 = T06(2,1); r22 = T06(2,2); r23 = T06(2,3); Py = T06(2,4);
    r31 = T06(3,1); r32 = T06(3,2); r33 = T06(3,3); Pz = T06(3,4);

    xE = Px - d6 * r13;
    yE = Py - d6 * r23;
    zE = Pz - d6 * r33;

    th1 = atan2(yE, xE);
    c1 = cos(th1); s1 = sin(th1);

    r_proj = c1 * xE + s1 * yE;
    MB = r_proj - a1;
    ME = zE - d1;
    BE = hypot(MB, ME);
    CE = hypot(a3, d4);
    angle_DCE = atan2(d4, a3);

    b = (a2^2 + CE^2 - BE^2) / (2 * a2 * CE);
    if abs(b) > 1 + 1e-5
        error('Tọa độ nằm ngoài tầm với tối đa của robot!');
    end
    b = max(min(b, 1), -1);

    c = (BE^2 + a2^2 - CE^2) / (2 * BE * a2);
    c = max(min(c, 1), -1);

    candidates_gui = [];

    elbow_sign = 1;
    angle_BCE = elbow_sign * atan2(sqrt(max(0, 1 - b^2)), b);
    th3 = angle_DCE - pi + angle_BCE;

    angle_CBE = elbow_sign * atan2(sqrt(max(0, 1 - c^2)), c);
    angle_EBM = atan2(ME, MB);
    th2 = angle_CBE + angle_EBM;

    c23 = cos(th2 + th3); s23 = sin(th2 + th3);
    L13 = r13*c1*c23 + r23*s1*c23 + r33*s23;
    L23 = r13*s1 - r23*c1;
    L33 = r13*c1*s23 + r23*s1*s23 - r33*c23;
    L33 = max(min(L33, 1), -1);

    for wrist_sign = [1, -1]
        s5 = wrist_sign * sqrt(max(0, 1 - L33^2));
        th5 = atan2(s5, L33);

        if abs(s5) < 1e-6
            th4 = deg2rad(q_dh_curr(4));
            L11 = r11*c1*c23 + r21*s1*c23 + r31*s23;
            L21 = r11*s1 - r21*c1;
            th6 = atan2(L21, L11) - th4;
        else
            th4 = atan2(L23 / s5, L13 / s5);
            L31 = r11*c1*s23 + r21*s1*s23 - r31*c23;
            L32 = r12*c1*s23 + r22*s1*s23 - r32*c23;
            th6 = atan2(L32 / s5, -L31 / s5);
        end

        q_dh_raw = wrap_to_180(rad2deg([th1, th2, th3, th4, th5, th6]));

        for k4 = [-360, 0, 360]
            for k6 = [-360, 0, 360]
                q_dh_try = q_dh_raw;
                q_dh_try(4) = q_dh_try(4) + k4;
                q_dh_try(6) = q_dh_try(6) + k6;

                q_gui_try = dh_to_gui(q_dh_try);
                if all(q_gui_try >= q_gui_min - 1e-2) && all(q_gui_try <= q_gui_max + 1e-2)
                    [T_chk, ~, ~, pts] = fk_irb1300_matrices(q_dh_try);
                    if norm(T_chk(1:3, 4) - T06(1:3, 4)) < 1.0 && is_collision_free(pts, q_gui_try)
                        candidates_gui = [candidates_gui; q_gui_try]; %#ok<AGROW>
                    end
                end
            end
        end
    end

    if isempty(candidates_gui)
        error('Tọa độ gây va chạm thân máy/mặt sàn hoặc vượt giới hạn khớp!');
    end

    weights = [1.5, 1.5, 1.2, 0.8, 0.8, 0.5];
    diffs = abs(candidates_gui - q_gui_curr) .* weights;
    costs = sum(diffs, 2);
    [~, best_idx] = min(costs);
    q_gui_best = round(candidates_gui(best_idx, :), 2);
end

function safe = is_collision_free(pts, q_gui)
    P_elbow  = pts(:, 2);
    P_wrist  = pts(:, 3);
    P_flange = pts(:, 4);

    if any([P_elbow(3), P_wrist(3), P_flange(3)] < 100)
        safe = false;
        return;
    end

    for idx = 2:4
        r_xy = hypot(pts(1, idx), pts(2, idx));
        z_pt = pts(3, idx);
        if z_pt < 620 && r_xy < 230
            safe = false;
            return;
        end
    end

    if q_gui(2) > 75 && q_gui(3) > 120
        safe = false;
        return;
    end

    safe = true;
end

function ang = wrap_to_180(ang)
    ang = mod(ang + 180, 360) - 180;
end

%% ========================================================================
%  3. DONG BO TRUC SANG SIMSCAPE MULTIBODY (robot1300a.slx)
%  ========================================================================
function sync_to_simulink(q_gui_deg, trigger_update)
    dir_sign  = [1, 1, -1, 1, 1, 1];
    q_cad_deg = q_gui_deg .* dir_sign;

    if ~trigger_update
        for k = 1:6
            assignin('base', sprintf('q%d', k), q_cad_deg(k));
        end
        return;
    end

    dataFile = 'robot1300_DataFile';
    if exist([dataFile, '.m'], 'file')
        evalin('base', sprintf('run(''%s.m'');', dataFile));
    end

    for k = 1:6
        assignin('base', sprintf('q%d', k), q_cad_deg(k));
    end

    modelName = 'robot1300a';
    if exist([modelName, '.slx'], 'file')
        if ~bdIsLoaded(modelName)
            load_system(modelName);
        end
        if ~strcmp(get_param(modelName, 'SimulationStatus'), 'stopped')
            set_param(modelName, 'SimulationCommand', 'stop');
        end
        warning('off', 'Simulink:Engine:SLXCacheRenamed');
        set_param(modelName, 'SimMechanicsOpenEditorOnUpdate', 'on');
        sim(modelName, 'StopTime', '0.6');
    end
end