

IF DB_ID(N'QLNhaHang') IS NULL
BEGIN
    CREATE DATABASE QLNhaHang;
END
GO

USE QLNhaHang;
GO

IF OBJECT_ID(N'dbo.VaiTro', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.VaiTro (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenVaiTro NVARCHAR(50) NOT NULL UNIQUE
    );
END
GO

IF OBJECT_ID(N'dbo.TaiKhoan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TaiKhoan (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenDangNhap NVARCHAR(50) NOT NULL UNIQUE,
        MatKhauHash NVARCHAR(200) NOT NULL,
        HoTen NVARCHAR(100) NOT NULL,
        VaiTroId INT NOT NULL,
        HoatDong BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_TaiKhoan_VaiTro FOREIGN KEY (VaiTroId) REFERENCES dbo.VaiTro(Id)
    );
END
GO

IF OBJECT_ID(N'dbo.DanhMuc', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DanhMuc (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenDanhMuc NVARCHAR(100) NOT NULL UNIQUE,
        MoTa NVARCHAR(300) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.MonAn', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MonAn (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenMon NVARCHAR(150) NOT NULL,
        MoTa NVARCHAR(500) NULL,
        Gia DECIMAL(18,0) NOT NULL CHECK (Gia >= 0),
        HinhAnh NVARCHAR(300) NULL,
        DanhMucId INT NOT NULL,
        ConPhucVu BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_MonAn_DanhMuc FOREIGN KEY (DanhMucId) REFERENCES dbo.DanhMuc(Id)
    );
END
GO

IF OBJECT_ID(N'dbo.Ban', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ban (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenBan NVARCHAR(50) NOT NULL UNIQUE,
        SoGhe INT NOT NULL CHECK (SoGhe > 0),
        TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Trống'
    );
END
GO

IF OBJECT_ID(N'dbo.DonHang', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DonHang (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        NgayTao DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        TenKhach NVARCHAR(100) NOT NULL,
        SoDienThoai NVARCHAR(20) NULL,
        BanId INT NULL,
        TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Mới',
        MaDatBan NVARCHAR(30) NULL,
        MaUuDai NVARCHAR(30) NULL,
        GiamGia DECIMAL(18,0) NOT NULL CONSTRAINT DF_DonHang_GiamGia DEFAULT (0),
        TongTien DECIMAL(18,0) NOT NULL DEFAULT 0,
        GhiChu NVARCHAR(300) NULL,
        CONSTRAINT FK_DonHang_Ban FOREIGN KEY (BanId) REFERENCES dbo.Ban(Id) ON DELETE SET NULL
    );
END
GO

IF OBJECT_ID(N'dbo.ChiTietDonHang', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ChiTietDonHang (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        DonHangId INT NOT NULL,
        MonAnId INT NOT NULL,
        SoLuong INT NOT NULL CHECK (SoLuong > 0),
        DonGia DECIMAL(18,0) NOT NULL CHECK (DonGia >= 0),
        CONSTRAINT FK_ChiTietDonHang_DonHang FOREIGN KEY (DonHangId) REFERENCES dbo.DonHang(Id) ON DELETE CASCADE,
        CONSTRAINT FK_ChiTietDonHang_MonAn FOREIGN KEY (MonAnId) REFERENCES dbo.MonAn(Id)
    );
END
GO

IF OBJECT_ID(N'dbo.DatBan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DatBan (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        TenKhach NVARCHAR(100) NOT NULL,
        SoDienThoai NVARCHAR(20) NOT NULL,
        NgayGio DATETIME2 NOT NULL,
        SoNguoi INT NOT NULL CHECK (SoNguoi > 0),
        BanId INT NULL,
        TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Chờ xác nhận',
        GhiChu NVARCHAR(300) NULL,
        MaDatBan NVARCHAR(30) NULL,
        BatDauPhucVuLuc DATETIME2 NULL,
        CONSTRAINT FK_DatBan_Ban FOREIGN KEY (BanId) REFERENCES dbo.Ban(Id) ON DELETE SET NULL
    );
END
GO

-- Bo sung cot cho database cu
IF COL_LENGTH(N'dbo.DonHang', N'MaDatBan') IS NULL
    ALTER TABLE dbo.DonHang ADD MaDatBan NVARCHAR(30) NULL;

IF COL_LENGTH(N'dbo.DonHang', N'MaUuDai') IS NULL
    ALTER TABLE dbo.DonHang ADD MaUuDai NVARCHAR(30) NULL;

IF COL_LENGTH(N'dbo.DonHang', N'GiamGia') IS NULL
    ALTER TABLE dbo.DonHang ADD GiamGia DECIMAL(18, 0) NOT NULL
        CONSTRAINT DF_DonHang_GiamGia DEFAULT (0);

IF COL_LENGTH(N'dbo.DatBan', N'MaDatBan') IS NULL
    ALTER TABLE dbo.DatBan ADD MaDatBan NVARCHAR(30) NULL;

IF COL_LENGTH(N'dbo.DatBan', N'BatDauPhucVuLuc') IS NULL
    ALTER TABLE dbo.DatBan ADD BatDauPhucVuLuc DATETIME2 NULL;
GO

-- Chi them du lieu demo khi ca 8 bang nghiep vu deu rong.
SET XACT_ABORT ON;
IF NOT EXISTS (SELECT 1 FROM dbo.VaiTro)
AND NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan)
AND NOT EXISTS (SELECT 1 FROM dbo.DanhMuc)
AND NOT EXISTS (SELECT 1 FROM dbo.MonAn)
AND NOT EXISTS (SELECT 1 FROM dbo.Ban)
AND NOT EXISTS (SELECT 1 FROM dbo.DonHang)
AND NOT EXISTS (SELECT 1 FROM dbo.ChiTietDonHang)
AND NOT EXISTS (SELECT 1 FROM dbo.DatBan)
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        SET IDENTITY_INSERT dbo.VaiTro ON;
        INSERT INTO dbo.VaiTro (Id, TenVaiTro) VALUES
        (1, N'Admin'),
        (2, N'NhanVien');
        SET IDENTITY_INSERT dbo.VaiTro OFF;

        SET IDENTITY_INSERT dbo.TaiKhoan ON;
        INSERT INTO dbo.TaiKhoan (Id, TenDangNhap, MatKhauHash, HoTen, VaiTroId, HoatDong) VALUES
        (1, N'admin', N'AQIDBAUGBwgJCgsMDQ4PEA==$RmblliwioiHcibr884EC00ulmd3CUmcUOwSaMg2nlDM=', N'Quản trị viên', 1, 1),
        (2, N'nhanvien', N'ERITFBUWFxgZGhscHR4fIA==$/GZLFOy39uWPOR5NqVPKmecLLkVqlRnfWT6R4MmUC5w=', N'Nhân viên phục vụ', 2, 1);
        SET IDENTITY_INSERT dbo.TaiKhoan OFF;

        SET IDENTITY_INSERT dbo.DanhMuc ON;
        INSERT INTO dbo.DanhMuc (Id, TenDanhMuc, MoTa) VALUES
        (1, N'Khai vị', N'Món nhẹ dùng trước bữa chính'),
        (2, N'Món chính', N'Các món ăn chính'),
        (3, N'Lẩu & Nướng', N'Lẩu và đồ nướng'),
        (4, N'Tráng miệng', N'Món ngọt kết thúc bữa ăn'),
        (5, N'Đồ uống', N'Nước giải khát');
        SET IDENTITY_INSERT dbo.DanhMuc OFF;

        SET IDENTITY_INSERT dbo.MonAn ON;
        INSERT INTO dbo.MonAn (Id, TenMon, MoTa, Gia, HinhAnh, DanhMucId, ConPhucVu) VALUES
        (1, N'Gỏi cuốn tôm thịt', N'Cuốn tươi với tôm, thịt, bún, rau thơm', 45000, N'/images/goi-cuon.jpg', 1, 1),
        (2, N'Chả giò hải sản', N'Chiên giòn, nhân hải sản', 55000, N'/images/cha-gio.jpg', 1, 1),
        (3, N'Cơm tấm sườn bì chả', N'Sườn nướng, bì, chả trứng', 65000, N'/images/com-tam.jpg', 2, 1),
        (4, N'Bò lúc lắc', N'Thịt bò Úc xào tỏi, khoai chiên', 129000, N'/images/bo-luc-lac.jpg', 2, 1),
        (5, N'Cá lóc nướng trui', N'Cá lóc nướng rơm, ăn kèm rau sống', 189000, N'/images/ca-loc-nuong.jpg', 2, 1),
        (6, N'Lẩu thái hải sản', N'Lẩu chua cay, hải sản tươi (2-3 người)', 329000, N'/images/lau-thai.jpg', 3, 1),
        (7, N'Ba chỉ bò nướng', N'Ba chỉ bò Mỹ ướp sốt đặc biệt', 159000, N'/images/ba-chi-bo.jpg', 3, 1),
        (8, N'Chè khúc bạch', N'Khúc bạch phô mai, hạnh nhân', 35000, N'/images/che-khuc-bach.jpg', 4, 1),
        (9, N'Trà đào cam sả', N'Trà đào, cam tươi, sả', 39000, N'/images/tra-dao.jpg', 5, 1),
        (10, N'Nước ép cam', N'Cam vắt nguyên chất', 42000, N'/images/nuoc-cam.jpg', 5, 1);
        SET IDENTITY_INSERT dbo.MonAn OFF;

        SET IDENTITY_INSERT dbo.Ban ON;
        INSERT INTO dbo.Ban (Id, TenBan, SoGhe, TrangThai) VALUES
        (1, N'Bàn 01', 2, N'Trống'),
        (2, N'Bàn 02', 4, N'Trống'),
        (3, N'Bàn 03', 4, N'Trống'),
        (4, N'Bàn 04', 6, N'Trống'),
        (5, N'Bàn 05', 8, N'Trống'),
        (6, N'VIP 01', 10, N'Trống');
        SET IDENTITY_INSERT dbo.Ban OFF;

        SET IDENTITY_INSERT dbo.DonHang ON;
        INSERT INTO dbo.DonHang (Id, NgayTao, TenKhach, SoDienThoai, BanId, TrangThai, TongTien, GhiChu) VALUES
        (1, DATEADD(DAY, -5, SYSDATETIME()), N'Nguyễn Văn An', N'0901234567', 1, N'Đã thanh toán', 259000, N'Khách ăn trưa tại bàn'),
        (2, DATEADD(DAY, -4, SYSDATETIME()), N'Trần Thị Bình', N'0912345678', 2, N'Đã thanh toán', 532000, N'Gia đình dùng bữa tối'),
        (3, DATEADD(DAY, -3, SYSDATETIME()), N'Lê Hoàng Cường', N'0987654321', 4, N'Đã thanh toán', 677000, N'Liên hoan nhóm bạn'),
        (4, DATEADD(DAY, -2, SYSDATETIME()), N'Phạm Minh Đức', N'0933445566', 3, N'Đã thanh toán', 453000, N'Khách tại bàn (Bàn 03)'),
        (5, DATEADD(DAY, -1, SYSDATETIME()), N'Võ Thị Hoa', N'0977889900', 6, N'Đã thanh toán', 905000, N'Tiếp khách phòng VIP'),
        (6, SYSDATETIME(), N'Đặng Quốc Khánh', N'0966554433', 2, N'Đã thanh toán', 383000, N'Khách ăn tại quán');
        SET IDENTITY_INSERT dbo.DonHang OFF;

        SET IDENTITY_INSERT dbo.ChiTietDonHang ON;
        INSERT INTO dbo.ChiTietDonHang (Id, DonHangId, MonAnId, SoLuong, DonGia) VALUES
        (1, 1, 1, 2, 45000),
        (2, 1, 3, 2, 65000),
        (3, 1, 9, 1, 39000),
        (4, 2, 2, 2, 55000),
        (5, 2, 6, 1, 329000),
        (6, 2, 9, 1, 39000),
        (7, 2, 4, 1, 54000),
        (8, 3, 5, 1, 189000),
        (9, 3, 6, 1, 329000),
        (10, 3, 7, 1, 159000),
        (11, 4, 4, 2, 129000),
        (12, 4, 7, 1, 159000),
        (13, 4, 8, 1, 36000),
        (14, 5, 6, 1, 329000),
        (15, 5, 7, 2, 159000),
        (16, 5, 4, 2, 129000),
        (17, 6, 1, 2, 45000),
        (18, 6, 5, 1, 189000),
        (19, 6, 3, 1, 65000),
        (20, 6, 9, 1, 39000);
        SET IDENTITY_INSERT dbo.ChiTietDonHang OFF;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
ELSE
    PRINT N'Bỏ qua dữ liệu mẫu vì database đã có dữ liệu.';
GO
