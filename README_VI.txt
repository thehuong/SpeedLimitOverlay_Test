SPEEDLIMIT VN - THU NGHIEM PiP 50 km/h
======================================

MUC DICH
--------
Chi thu nghiem mot khung Picture-in-Picture (PiP) hien thi so 50 km/h
khi chuyen sang Google Maps. Chua doc GPS, chua co ban do, chua tinh toc do.

CAN BIET TRUOC
--------------
- Day la thu nghiem ky thuat. Chua co gi dam bao iOS se chap nhan PiP
  cho muc dich hien thi chi so rieng.
- Khung PiP la hinh chu nhat co nen toi, khong phai bong bong trong suot
  giong VIETMAP OMNI.
- IPA duoc build o dang unsigned; can ky tren may Windows bang Sideloadly.
- Khong dua Apple ID, mat khau, khoa rieng hoac du lieu ca nhan vao GitHub.
- Khong can mua Apple Developer Program de thu nghiem sideload co ban.
- Tai khoan Apple mien phi thuong can lam moi chu ky ung dung sau 7 ngay.

PHAN MEM
--------
1. Tai khoan GitHub.
2. Windows 10.
3. Sideloadly: https://sideloadly.io/
4. Apple Devices hoac driver Apple de Windows nhan iPhone.
5. iPhone SE 3.

TAO REPOSITORY VA BUILD
-----------------------
1. Tao repository GitHub moi.
2. De repository PUBLIC neu muon dung macOS GitHub-hosted runner theo
   chinh sach mien phi danh cho repository cong khai.
   Luu y: ma nguon trong repository public se cong khai.
3. Giai nen goi ZIP nay tren Windows.
4. Upload cac file va thu muc ben trong vao repository, giu nguyen cau truc.
5. Mo tab Actions.
6. Neu GitHub hoi, bam enable workflow.
7. Workflow tu chay khi push len nhanh main; hoac chon workflow
   "Build iOS PiP test" > Run workflow.
8. Khi hoan tat, mo run thanh cong va tai artifact
   "SpeedLimitOverlay-unsigned-IPA".
9. Giai nen artifact, lay file SpeedLimitOverlay-unsigned.ipa.

CAI LEN IPHONE
--------------
1. Cai Sideloadly tren Windows tu trang chinh thuc.
2. Ket noi iPhone bang cap USB, mo khoa may va bam Trust neu duoc hoi.
3. Mo Sideloadly va chon file SpeedLimitOverlay-unsigned.ipa.
4. Nhap Apple ID truc tiep trong Sideloadly de ky ung dung.
   Khong gui thong tin dang nhap cho ChatGPT.
5. Bam Start va cho cai dat hoan tat.
6. Neu iPhone yeu cau tin cay nha phat trien, vao:
   Settings > General > VPN & Device Management.
7. Mo SpeedLimit Test.

CACH KIEM TRA
--------------
1. Mo SpeedLimit Test.
2. Xem truoc hinh 50 km/h trong ung dung.
3. Bam "BAT CUA SO NOI 50 km/h".
4. Cho iOS mo cua so PiP.
5. Ve Home, mo Google Maps.
6. Kiem tra cua so 50 co con hien tren Google Maps khong.
7. Thu keo cua so vao goc khac, thu thu nho/mo rong.
8. Ghi lai thong bao loi neu PiP khong bat dau.

NEU BUILD THAT BAI
------------------
Mo GitHub > Actions > run bi loi > job build.
Sao chep phan loi dau tien va gui lai de sua.
Khong can mua dich vu build tra phi truoc khi xem loi.

GIOI HAN KET QUA
----------------
Neu thanh cong, ket qua chi chung minh iOS cho hien mot cua so PiP
co noi dung so 50 tren Google Maps.
No khong chung minh co the lam bong bong nho/trong suot nhu VIETMAP,
khong chung minh app se duoc App Store chap nhan, va khong phai
phuong an an toan de xem khi lai xe. Hay thu nghiem khi xe dung yen.
