function gui_irb1300()
% GUI_IRB1300 Giao dien dieu khien Dong hoc Robot ABB IRB 1300 - 7/1.4

    workDir = 'D:\do_an_ktrb\code';
    if exist(workDir, 'dir')
        cd(workDir);
    end

    q_default = [0, 0, 0, 0, 0, 0];
    q_current = q_default;
    q_min     = [-180, -155, -69, -230, -130, -400];
    q_max     = [ 180,   95, 210,  230,  130,  400];
    lastMode  = 'FK';

    bgMain   = [0.95, 0.96, 0.97];
    bgCard   = [1.00, 1.00, 1.00];
    bgSub    = [0.97, 0.98, 0.99];
    colOrange= [0.95, 0.45, 0.10];
    colNavy  = [0.08, 0.16, 0.35];
    colGray  = [0.85, 0.87, 0.89];

    fig = uifigure('Name', 'Mo Phong & Dieu Khien Dong Hoc Robot ABB IRB 1300', ...
                   'Color', bgMain, 'Position', [30, 50, 760, 690]);

    %% HEADER
    pnlHeader = uipanel(fig, 'BackgroundColor', bgCard, 'BorderType', 'none', ...
                        'Position', [12, 575, 736, 105]);

    if exist('Logo HCM-UTE_ 1.png', 'file')
        uiimage(pnlHeader, 'ImageSource', 'Logo HCM-UTE_ 1.png', ...
                'Position', [14, 24, 68, 68]);
    end
    uilabel(pnlHeader, 'Text', 'HCMUTE', 'FontWeight', 'bold', 'FontSize', 11, ...
            'FontColor', [0.05, 0.25, 0.65], 'HorizontalAlignment', 'center', ...
            'Position', [10, 4, 76, 18]);

    if exist('log khoa.png', 'file')
        uiimage(pnlHeader, 'ImageSource', 'log khoa.png', ...
                'Position', [654, 24, 68, 68]);
    end
    uilabel(pnlHeader, 'Text', 'FME - HCMUTE', 'FontWeight', 'bold', 'FontSize', 10, ...
            'FontColor', [0.05, 0.45, 0.65], 'HorizontalAlignment', 'center', ...
            'Position', [646, 4, 84, 18]);

    uilabel(pnlHeader, 'Text', 'TRƯỜNG ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP.HCM', ...
            'FontWeight', 'bold', 'FontSize', 11, 'FontColor', colNavy, ...
            'Position', [95, 80, 310, 20]);

    lblBadge = uilabel(pnlHeader, 'Text', '  ABB ROBOTICS • 6-DOF MANIPULATOR  ', ...
                       'FontWeight', 'bold', 'FontSize', 10, 'FontColor', 'white', ...
                       'BackgroundColor', colOrange, 'HorizontalAlignment', 'center', ...
                       'Position', [410, 81, 230, 20]); %#ok<NASGU>

    uilabel(pnlHeader, 'Text', 'MÔ PHỎNG & ĐIỀU KHIỂN ĐỘNG HỌC ROBOT ABB IRB1300', ...
            'FontWeight', 'bold', 'FontSize', 15, 'FontColor', colNavy, ...
            'HorizontalAlignment', 'center', 'Position', [90, 40, 556, 32]);

    uilabel(pnlHeader, 'Text', 'SolidWorks 3D Model • Forward & Inverse Kinematics (IRB1300-7/1.4)', ...
            'FontSize', 11, 'FontColor', [0.4, 0.45, 0.5], ...
            'HorizontalAlignment', 'center', 'Position', [90, 14, 556, 22]);

    %% BODY
    pnlBody = uipanel(fig, 'BackgroundColor', bgCard, 'BorderType', 'none', ...
                      'Position', [12, 12, 736, 553]);

    %% 1. DONG HOC THUAN (FK)
    uilabel(pnlBody, 'Text', '●', 'FontSize', 18, 'FontColor', colOrange, ...
            'Position', [18, 515, 22, 26]);
    uilabel(pnlBody, 'Text', 'ĐỘNG HỌC THUẬN (FK)', 'FontWeight', 'bold', ...
            'FontSize', 14, 'FontColor', colNavy, 'Position', [40, 515, 300, 26]);
    uilabel(pnlBody, 'Text', 'Nhập hoặc bấm -/+ (±5°) cho 6 góc khớp — bấm Set để render mô hình 3D', ...
            'FontSize', 11, 'FontColor', [0.45, 0.48, 0.52], 'Position', [40, 495, 520, 20]);

    editsFK = gobjects(1, 6);
    for i = 1:6
        xCard = 18 + (i - 1) * 118;
        card = uipanel(pnlBody, 'BackgroundColor', bgSub, 'Position', [xCard, 402, 110, 88]);

        uilabel(card, 'Text', sprintf('THETA_%d (°)', i), 'FontWeight', 'bold', ...
                'FontSize', 10.5, 'FontColor', colNavy, 'HorizontalAlignment', 'center', ...
                'Position', [4, 65, 102, 18]);

        editsFK(i) = uieditfield(card, 'numeric', 'Value', q_default(i), ...
                                 'Limits', [q_min(i), q_max(i)], ...
                                 'ValueDisplayFormat', '%.2f', 'FontWeight', 'bold', ...
                                 'HorizontalAlignment', 'center', ...
                                 'Position', [6, 36, 54, 24], ...
                                 'ValueChangedFcn', @(~, ~) markFK());

        uibutton(card, 'Text', '-', 'FontWeight', 'bold', ...
                 'Position', [63, 36, 20, 24], ...
                 'ButtonPushedFcn', @(~, ~) stepFK(i, -5));

        uibutton(card, 'Text', '+', 'FontWeight', 'bold', ...
                 'Position', [85, 36, 20, 24], ...
                 'ButtonPushedFcn', @(~, ~) stepFK(i, +5));

        uilabel(card, 'Text', sprintf('[%d°, %d°]', q_min(i), q_max(i)), ...
                'FontSize', 9.5, 'FontColor', [0.45, 0.48, 0.52], ...
                'HorizontalAlignment', 'center', 'Position', [4, 8, 102, 18]);
    end

    uilabel(pnlBody, 'Text', 'Vị trí đầu công tác X, Y, Z', 'FontWeight', 'bold', ...
            'FontSize', 11, 'FontColor', [0.3, 0.35, 0.4], 'Position', [18, 375, 250, 20]);

    lblXYZ_FK = gobjects(1, 3);
    namesXYZ  = {'X (mm)', 'Y (mm)', 'Z (mm)'};
    for k = 1:3
        xBox = 18 + (k - 1) * 236;
        box = uipanel(pnlBody, 'BackgroundColor', bgSub, 'Position', [xBox, 312, 228, 58]);
        uilabel(box, 'Text', namesXYZ{k}, 'FontWeight', 'bold', 'FontSize', 10.5, ...
                'FontColor', [0.4, 0.45, 0.5], 'HorizontalAlignment', 'center', ...
                'Position', [10, 34, 208, 18]);
        lblXYZ_FK(k) = uilabel(box, 'Text', '0', 'FontWeight', 'bold', 'FontSize', 15, ...
                               'FontColor', colOrange, 'HorizontalAlignment', 'center', ...
                               'Position', [10, 6, 208, 26]);
    end

    %% 2. DONG HOC NGUOC (IK)
    uilabel(pnlBody, 'Text', '●', 'FontSize', 18, 'FontColor', colOrange, ...
            'Position', [18, 270, 22, 26]);
    uilabel(pnlBody, 'Text', 'ĐỘNG HỌC NGƯỢC (IK)', 'FontWeight', 'bold', ...
            'FontSize', 14, 'FontColor', colNavy, 'Position', [40, 270, 300, 26]);
    uilabel(pnlBody, 'Text', 'Nhập hoặc bấm -/+ (±50 mm) cho tọa độ X, Y, Z — bấm Set để giải và render mô hình 3D', ...
            'FontSize', 11, 'FontColor', [0.45, 0.48, 0.52], 'Position', [40, 250, 560, 20]);

    editsIK = gobjects(1, 3);
    for k = 1:3
        xBox = 18 + (k - 1) * 236;
        box = uipanel(pnlBody, 'BackgroundColor', bgSub, 'Position', [xBox, 176, 228, 68]);

        uilabel(box, 'Text', namesXYZ{k}, 'FontWeight', 'bold', 'FontSize', 10.5, ...
                'FontColor', colNavy, 'HorizontalAlignment', 'center', ...
                'Position', [10, 44, 208, 18]);

        editsIK(k) = uieditfield(box, 'numeric', 'Value', 0, ...
                                 'ValueDisplayFormat', '%.2f', 'FontWeight', 'bold', ...
                                 'FontSize', 13, 'HorizontalAlignment', 'center', ...
                                 'Position', [14, 10, 128, 28], ...
                                 'ValueChangedFcn', @(~, ~) markIK());

        uibutton(box, 'Text', '-', 'FontWeight', 'bold', 'FontSize', 13, ...
                 'Position', [148, 10, 32, 28], ...
                 'ButtonPushedFcn', @(~, ~) stepIK(k, -50));

        uibutton(box, 'Text', '+', 'FontWeight', 'bold', 'FontSize', 13, ...
                 'Position', [184, 10, 32, 28], ...
                 'ButtonPushedFcn', @(~, ~) stepIK(k, +50));
    end

    uilabel(pnlBody, 'Text', 'Kết quả 6 góc Theta (°) — Nghiệm tối ưu gần vị trí hiện tại', ...
            'FontWeight', 'bold', 'FontSize', 11, 'FontColor', [0.3, 0.35, 0.4], ...
            'Position', [18, 148, 420, 20]);

    lblTheta_IK = gobjects(1, 6);
    for i = 1:6
        xCard = 18 + (i - 1) * 118;
        card = uipanel(pnlBody, 'BackgroundColor', bgSub, 'Position', [xCard, 84, 110, 58]);
        uilabel(card, 'Text', sprintf('THETA %d (°)', i), 'FontWeight', 'bold', ...
                'FontSize', 10, 'FontColor', [0.4, 0.45, 0.5], ...
                'HorizontalAlignment', 'center', 'Position', [4, 34, 102, 18]);
        lblTheta_IK(i) = uilabel(card, 'Text', num2str(q_default(i)), 'FontWeight', 'bold', ...
                                 'FontSize', 14, 'FontColor', colOrange, ...
                                 'HorizontalAlignment', 'center', 'Position', [4, 6, 102, 24]);
    end

    %% 3. NUT SET & DEFAULTS
    uibutton(pnlBody, 'Text', 'SET', 'FontWeight', 'bold', 'FontSize', 16, ...
             'BackgroundColor', colOrange, 'FontColor', 'white', ...
             'Position', [18, 22, 345, 46], ...
             'ButtonPushedFcn', @(~, ~) onPressSet());

    uibutton(pnlBody, 'Text', 'defaults', 'FontWeight', 'bold', 'FontSize', 16, ...
             'BackgroundColor', colGray, 'FontColor', [0.25, 0.28, 0.32], ...
             'Position', [373, 22, 345, 46], ...
             'ButtonPushedFcn', @(~, ~) onPressDefaults());

    lblStatus = uilabel(pnlBody, 'Text', 'Trạng thái: Sẵn sàng kết nối Simscape robot1300a', ...
                        'FontSize', 10, 'FontColor', [0.35, 0.4, 0.45], ...
                        'Position', [18, 2, 700, 18]);

    onPressDefaults();

    %% CALLBACKS
    function markFK()
        lastMode = 'FK';
        lblStatus.Text = 'Chế độ chờ: Động học thuận (FK) — Bấm SET để cập nhật tọa độ & chạy mô hình 3D';
    end

    function markIK()
        lastMode = 'IK';
        lblStatus.Text = 'Chế độ chờ: Động học ngược (IK) — Bấm SET để giải góc tối ưu & chạy mô hình 3D';
    end

    function stepFK(idx, delta)
        newVal = editsFK(idx).Value + delta;
        newVal = max(min(newVal, q_max(idx)), q_min(idx));
        editsFK(idx).Value = newVal;
        markFK();
    end

    function stepIK(idx, delta)
        editsIK(idx).Value = editsIK(idx).Value + delta;
        markIK();
    end

    function onPressSet()
        try
            if strcmp(lastMode, 'FK')
                q_in = arrayfun(@(e) e.Value, editsFK);
                checkCollision3D(q_in);
                [~, P_xyz] = main('fk', q_in);

                q_current = q_in;
                for k = 1:3
                    lblXYZ_FK(k).Text = sprintf('%.2f', P_xyz(k));
                    editsIK(k).Value  = round(P_xyz(k), 2);
                end
                for i = 1:6
                    lblTheta_IK(i).Text = sprintf('%.2f', q_in(i));
                end
                lblStatus.Text = sprintf('Đã chạy FK -> Vị trí [X=%.2f, Y=%.2f, Z=%.2f] mm', P_xyz);
            else
                P_in = arrayfun(@(e) e.Value, editsIK);
                [q_opt, ~] = main('ik', P_in, q_current);
                checkCollision3D(q_opt);
                [~, P_chk] = main('fk', q_opt);

                q_current = q_opt;
                for i = 1:6
                    lblTheta_IK(i).Text = sprintf('%.2f', q_opt(i));
                    editsFK(i).Value    = q_opt(i);
                end
                for k = 1:3
                    lblXYZ_FK(k).Text = sprintf('%.2f', P_chk(k));
                end
                lblStatus.Text = sprintf('Đã giải IK tối ưu -> Góc [%.1f, %.1f, %.1f, %.1f, %.1f, %.1f]°', q_opt);
            end
        catch ME
            lblStatus.Text = ['Lỗi: ', ME.message];
            uialert(fig, ME.message, 'Cảnh báo vùng làm việc / Va chạm');
        end
    end

    function onPressDefaults()
        [q_def, ~, P_xyz] = main('defaults');
        q_current = q_def;
        lastMode  = 'FK';

        for i = 1:6
            editsFK(i).Value    = q_def(i);
            lblTheta_IK(i).Text = sprintf('%.2f', q_def(i));
        end
        for k = 1:3
            lblXYZ_FK(k).Text = sprintf('%.2f', P_xyz(k));
            editsIK(k).Value  = round(P_xyz(k), 2);
        end
        lblStatus.Text = 'Đã đưa robot về trạng thái mặc định [0, 0, 0, 0, 0, 0]°';
    end

    %% BO KIEM TRA VA CHAM DUA THEO GOC XOAY KHOP
    function checkCollision3D(q_gui)
        for idx = 1:6
            if q_gui(idx) < q_min(idx) - 1e-6 || q_gui(idx) > q_max(idx) + 1e-6
                error('THETA_%d (%.2f°) vượt giới hạn cho phép [%d°, %d°]!', ...
                      idx, q_gui(idx), q_min(idx), q_max(idx));
            end
        end

        if q_gui(2) > 85 && q_gui(3) > 195
            error('Cảnh báo góc biên: THETA_2 (%.2f°) kết hợp THETA_3 (%.2f°) đang ở vùng cực biên phía sau!', ...
                  q_gui(2), q_gui(3));
        end
    end
end