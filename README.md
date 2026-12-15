# Mô phỏng & Điều khiển Động học Robot ABB IRB 1300 - 7/1.4 (6-DOF)

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=YOUR_USERNAME/YOUR_REPO&file=gui_irb1300.m)
![MATLAB](https://img.shields.io/badge/MATLAB-R2025a-orange.svg)
![Simscape Multibody](https://img.shields.io/badge/Simscape_Multibody-25.1-blue.svg)

> **Lưu ý khi dùng nút "Open in MATLAB Online":** Thay `YOUR_USERNAME/YOUR_REPO` trong link badge ở đầu file `README.md` bằng tên GitHub và tên repository của bạn để người xem có thể bấm chạy trực tiếp trên trình duyệt qua MATLAB Online.

---

## 1. Giới thiệu

Dự án mô phỏng và điều khiển động học thuận (FK) và động học ngược (IK) cho tay máy công nghiệp **ABB IRB 1300 - 7/1.4 (6 bậc tự do)**, kết hợp giữa tính toán giải tích trên **MATLAB**, giao diện điều khiển trực quan (`uifigure`), và mô hình 3D vật lý nhập từ **SolidWorks** sang **Simscape Multibody**.

### Tính năng chính
- **Động học thuận (Forward Kinematics - FK):** Tính ma trận biến đổi đồng nhất $^0T_6$ và tọa độ đầu công tác $(X, Y, Z)$ từ 6 góc khớp $\theta_1 \dots \theta_6$.
- **Động học ngược tối ưu (Inverse Kinematics - IK):** Giải nghiệm góc khớp từ tọa độ đích $(X, Y, Z)$, tự động lọc nghiệm tránh va chạm thân máy / mặt sàn / giới hạn khớp, và chọn nghiệm tối ưu gần cấu hình hiện tại nhất.
- **Giao diện GUI (`gui_irb1300.m`):** Nhập trực tiếp hoặc tăng/giảm nhanh góc khớp ($\pm 5^\circ$) và tọa độ ($\pm 50\text{ mm}$), nút `SET` để tính toán & render 3D, nút `defaults` để đưa robot về vị trí Home.
- **Đồng bộ 3D Simscape Multibody (`robot1300a.slx`):** Tự động cập nhật biến `q1..q6` sang workspace và chạy mô phỏng 3D Mechanics Explorer.

---

## 2. Kiến trúc hệ thống

```mermaid
flowchart LR
    A["gui_irb1300.m<br/>(Giao diện người dùng)"] -->|"main('fk' / 'ik' / 'defaults')"| B["main.m<br/>(Tính toán FK / IK & Kiểm tra va chạm)"]
    C["Command Window<br/>(Chạy lệnh trực tiếp)"] --> B
    B -->|"Nạp thông số CAD"| D["robot1300_DataFile.m<br/>(Thông số RigidTransform & Inertia)"]
    B -->|"Cập nhật q1..q6 & sim()"| E["robot1300a.slx<br/>(Mô hình 3D Simscape Multibody)"]
    E --> F["Mechanics Explorer 3D<br/>(*.STEP Links 0..6)"]
```

---

## 3. Cấu trúc thư mục

| Tập tin / Thư mục | Mô tả |
| :--- | :--- |
| `gui_irb1300.m` | Giao diện điều khiển MATLAB (`uifigure`) cho FK, IK, kiểm tra va chạm biên và đồng bộ Simscape |
| `main.m` | Chương trình lõi tính động học thuận/ngược, lọc va chạm và hàm `sync_to_simulink` |
| `robot1300a.slx` | Mô hình Simulink / Simscape Multibody 3D của robot ABB IRB 1300 |
| `robot1300_DataFile.m` | Dữ liệu thông số hình học & quán tính được xuất tự động từ `smimport` (Simscape Multibody 25.1) |
| `robot1300.xml` | File XML mô tả lắp ráp xuất từ SolidWorks sang Simscape Multibody |
| `IRB1300 ... link0..6.STEP` | 7 file CAD 3D (`.STEP`) của các khâu từ `link0` (đế) đến `link6` (mặt bích) |
| `Logo HCM-UTE_ 1.png`, `log khoa.png` | Logo trường và khoa hiển thị trên header của GUI |
| `robot1300a.slxc`, `slprj/` | File cache biên dịch của Simulink (tự sinh khi chạy mô phỏng) |

---

## 4. Thông số động học & Giới hạn khớp

### Kích thước hình học (mm)
| Tham số | $d_1$ | $a_1$ | $a_2$ | $a_3$ | $d_4$ | $d_6$ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Giá trị (mm)** | `544` | `150` | `575` | `40` | `675` | `98.5` |

### Giới hạn góc khớp (Hệ tọa độ GUI, Home = `[0, 0, 0, 0, 0, 0]°`)
> Lưu ý quy đổi nội bộ sang bảng DH: $\theta_{2,\text{DH}} = \theta_{2,\text{GUI}} + 90^\circ$.

| Khớp | $\theta_1$ | $\theta_2$ | $\theta_3$ | $\theta_4$ | $\theta_5$ | $\theta_6$ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Min (°)** | `-180` | `-155` | `-69` | `-230` | `-130` | `-400` |
| **Max (°)** | `+180` | `+95` | `+210` | `+230` | `+130` | `+400` |

---

## 5. Yêu cầu hệ thống

- **MATLAB** (khuyến nghị **R2025a** trở lên để mở trực tiếp `robot1300a.slx` và `robot1300_DataFile.m` phiên bản `25.1`).
- **Simulink** & **Simscape Multibody**.

---

## 6. Hướng dẫn chạy chương trình

### Cách 1: Chạy trực tiếp trên trình duyệt (MATLAB Online)
1. Bấm vào nút **Open in MATLAB Online** ở đầu trang này.
2. Đăng nhập tài khoản MathWorks (hỗ trợ tài khoản trường/Campus License hoặc bản miễn phí 20 giờ/tháng).
3. MATLAB Online sẽ tự động clone repository về workspace. Trong Command Window của MATLAB Online, chạy `gui_irb1300` hoặc `main`.

### Cách 2: Chạy trên máy tính (MATLAB Desktop)
1. Clone hoặc tải repository về máy:
   ```bash
   git clone https://github.com/YOUR_USERNAME/YOUR_REPO.git
   ```
2. Mở MATLAB và trỏ **Current Folder** vào thư mục vừa tải (`cd path/to/robot1300a`).

#### A. Chạy bằng Giao diện GUI (Khuyên dùng)
Trong MATLAB Command Window, gõ:
```matlab
gui_irb1300
```
- **Chế độ FK:** Nhập 6 góc khớp hoặc bấm `+/-` ($\pm 5^\circ$), sau đó bấm **SET** để xem tọa độ $(X, Y, Z)$ và cập nhật mô hình 3D.
- **Chế độ IK:** Nhập tọa độ $(X, Y, Z)$ mong muốn hoặc bấm `+/-` ($\pm 50\text{ mm}$), sau đó bấm **SET** để giải 6 góc khớp tối ưu và cập nhật mô hình 3D.
- **Nút `defaults`:** Đưa robot về trạng thái Home `[0, 0, 0, 0, 0, 0]°`.

#### B. Chạy bằng Lệnh trong Command Window (`main.m`)
1. **Kiểm tra nhanh mặc định (Home, FK ví dụ & IK tối ưu):**
   ```matlab
   main
   ```
2. **Tính Động học thuận (FK) & đồng bộ Simscape:**
   ```matlab
   [T06, P_xyz] = main('fk', [0, 30, -20, 0, 45, 0])
   ```
3. **Tính Động học ngược (IK) từ tọa độ đích `[X; Y; Z]` (mm):**
   ```matlab
   q_current = [0, 0, 0, 0, 0, 0];
   [q_opt, T06_new] = main('ik', [700; 200; 900], q_current)
   ```
4. **Đưa về trạng thái mặc định:**
   ```matlab
   [q_def, T06, P_xyz] = main('defaults')
   ```

---

## 7. Minh họa giao diện & Mô phỏng 3D

*(Bạn có thể chụp ảnh màn hình GUI `gui_irb1300` và cửa sổ 3D Mechanics Explorer hoặc quay GIF rồi kéo thả trực tiếp vào đây khi sửa `README.md` trên GitHub để người xem thấy trực quan hơn.)*
