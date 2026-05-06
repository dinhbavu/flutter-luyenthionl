-- ============================================================
--  LUYỆN THI ONLINE — Database Schema (PostgreSQL / Supabase)
--  Chỉ chứa cấu trúc bảng + tài khoản admin mặc định
-- ============================================================

-- BƯỚC 0: XÓA HẾT
DROP TABLE IF EXISTS hang_doi_that_bai CASCADE;
DROP TABLE IF EXISTS hang_doi CASCADE;
DROP TABLE IF EXISTS phien_lam_viec CASCADE;
DROP TABLE IF EXISTS bo_nho_dem_khoa CASCADE;
DROP TABLE IF EXISTS bo_nho_dem CASCADE;
DROP TABLE IF EXISTS lich_su_migration CASCADE;
DROP TABLE IF EXISTS lop_hoc_de_thi CASCADE;
DROP TABLE IF EXISTS lop_hoc_hoc_sinh CASCADE;
DROP TABLE IF EXISTS lop_hoc CASCADE;
DROP TABLE IF EXISTS chon_dap_an CASCADE;
DROP TABLE IF EXISTS luot_thi CASCADE;
DROP TABLE IF EXISTS de_thi_cau_hoi CASCADE;
DROP TABLE IF EXISTS de_thi CASCADE;
DROP TABLE IF EXISTS dap_an CASCADE;
DROP TABLE IF EXISTS cau_hoi CASCADE;
DROP TABLE IF EXISTS chuong CASCADE;
DROP TABLE IF EXISTS mon_hoc CASCADE;
DROP TABLE IF EXISTS vai_tro_co_quyen CASCADE;
DROP TABLE IF EXISTS nguoi_dung_co_quyen CASCADE;
DROP TABLE IF EXISTS nguoi_dung_co_vai_tro CASCADE;
DROP TABLE IF EXISTS quyen_han CASCADE;
DROP TABLE IF EXISTS vai_tro CASCADE;
DROP TABLE IF EXISTS dat_lai_mat_khau CASCADE;
DROP TABLE IF EXISTS nguoi_dung CASCADE;

DROP TYPE IF EXISTS nguon_cau_hoi CASCADE;
DROP TYPE IF EXISTS loai_de_thi CASCADE;
DROP TYPE IF EXISTS trang_thai_de_thi CASCADE;
DROP TYPE IF EXISTS trang_thai_luot_thi CASCADE;
DROP FUNCTION IF EXISTS get_leaderboard() CASCADE;

-- ============================================================
-- ENUM TYPES
-- ============================================================
CREATE TYPE nguon_cau_hoi AS ENUM ('tu_nhap', 'import_excel', 'ai_tao');
CREATE TYPE loai_de_thi AS ENUM ('co_dinh', 'ngau_nhien');
CREATE TYPE trang_thai_de_thi AS ENUM ('nhap', 'dang_mo', 'da_dong');
CREATE TYPE trang_thai_luot_thi AS ENUM ('dang_lam', 'da_nop', 'het_gio');

-- ============================================================
-- 1. nguoi_dung (users)
-- ============================================================
CREATE TABLE nguoi_dung (
  id             BIGSERIAL        PRIMARY KEY,
  ho_ten         VARCHAR(255)     NOT NULL,
  email          VARCHAR(255)     NOT NULL UNIQUE,
  email_xac_nhan TIMESTAMPTZ      NULL DEFAULT NULL,
  mat_khau       VARCHAR(255)     NOT NULL DEFAULT '',
  anh_dai_dien   VARCHAR(255)     NULL DEFAULT NULL,
  hoat_dong      SMALLINT         NOT NULL DEFAULT 1,
  token_ghi_nho  VARCHAR(100)     NULL DEFAULT NULL,
  tao_luc        TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
  cap_nhat_luc   TIMESTAMPTZ      NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 2. dat_lai_mat_khau (password_reset_tokens)
-- ============================================================
CREATE TABLE dat_lai_mat_khau (
  email   VARCHAR(255) NOT NULL PRIMARY KEY,
  token   VARCHAR(255) NOT NULL,
  tao_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 3. vai_tro (roles)
-- ============================================================
CREATE TABLE vai_tro (
  id           BIGSERIAL    PRIMARY KEY,
  name         VARCHAR(255) NOT NULL,
  guard_name   VARCHAR(255) NOT NULL DEFAULT 'web',
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  UNIQUE (name, guard_name)
);

-- ============================================================
-- 4. quyen_han (permissions)
-- ============================================================
CREATE TABLE quyen_han (
  id           BIGSERIAL    PRIMARY KEY,
  name         VARCHAR(255) NOT NULL,
  guard_name   VARCHAR(255) NOT NULL DEFAULT 'web',
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  UNIQUE (name, guard_name)
);

-- ============================================================
-- 5. nguoi_dung_co_vai_tro (model_has_roles)
-- ============================================================
CREATE TABLE nguoi_dung_co_vai_tro (
  vai_tro_id   BIGINT       NOT NULL REFERENCES vai_tro(id) ON DELETE CASCADE,
  model_type   VARCHAR(255) NOT NULL,
  model_id     BIGINT       NOT NULL,
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  PRIMARY KEY (vai_tro_id, model_id, model_type)
);
CREATE INDEX idx_ndcvt_model ON nguoi_dung_co_vai_tro (model_id, model_type);

-- ============================================================
-- 6. nguoi_dung_co_quyen (model_has_permissions)
-- ============================================================
CREATE TABLE nguoi_dung_co_quyen (
  quyen_han_id BIGINT       NOT NULL REFERENCES quyen_han(id) ON DELETE CASCADE,
  model_type   VARCHAR(255) NOT NULL,
  model_id     BIGINT       NOT NULL,
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  PRIMARY KEY (quyen_han_id, model_id, model_type)
);
CREATE INDEX idx_ndcq_model ON nguoi_dung_co_quyen (model_id, model_type);

-- ============================================================
-- 7. vai_tro_co_quyen (role_has_permissions)
-- ============================================================
CREATE TABLE vai_tro_co_quyen (
  quyen_han_id BIGINT      NOT NULL REFERENCES quyen_han(id) ON DELETE CASCADE,
  vai_tro_id   BIGINT      NOT NULL REFERENCES vai_tro(id)   ON DELETE CASCADE,
  tao_luc      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (quyen_han_id, vai_tro_id)
);

-- ============================================================
-- 8. mon_hoc (subjects)
-- ============================================================
CREATE TABLE mon_hoc (
  id           BIGSERIAL    PRIMARY KEY,
  ten          VARCHAR(255) NOT NULL,
  mo_ta        TEXT         NULL DEFAULT NULL,
  hinh_anh     VARCHAR(255) NULL DEFAULT NULL,
  hoat_dong    SMALLINT     NOT NULL DEFAULT 1,
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  xoa_luc      TIMESTAMPTZ  NULL DEFAULT NULL
);

-- ============================================================
-- 9. chuong (chapters)
-- ============================================================
CREATE TABLE chuong (
  id           BIGSERIAL    PRIMARY KEY,
  mon_hoc_id   BIGINT       NOT NULL REFERENCES mon_hoc(id) ON DELETE CASCADE,
  tieu_de      VARCHAR(255) NOT NULL,
  mo_ta        TEXT         NULL DEFAULT NULL,
  thu_tu       INT          NOT NULL DEFAULT 0,
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_chuong_mon_hoc ON chuong (mon_hoc_id);

-- ============================================================
-- 10. cau_hoi (questions)
-- ============================================================
CREATE TABLE cau_hoi (
  id           BIGSERIAL       PRIMARY KEY,
  chuong_id    BIGINT          NOT NULL REFERENCES chuong(id) ON DELETE CASCADE,
  noi_dung     TEXT            NOT NULL,
  hinh_anh     VARCHAR(255)    NULL DEFAULT NULL,
  do_kho       SMALLINT        NOT NULL DEFAULT 1,
  giai_thich   TEXT            NULL DEFAULT NULL,
  nguon        nguon_cau_hoi   NOT NULL DEFAULT 'tu_nhap',
  tao_boi      BIGINT          NOT NULL REFERENCES nguoi_dung(id),
  tao_luc      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  xoa_luc      TIMESTAMPTZ     NULL DEFAULT NULL
);
CREATE INDEX idx_cau_hoi_chuong  ON cau_hoi (chuong_id);
CREATE INDEX idx_cau_hoi_tao_boi ON cau_hoi (tao_boi);

-- ============================================================
-- 11. dap_an (answers)
-- ============================================================
CREATE TABLE dap_an (
  id           BIGSERIAL   PRIMARY KEY,
  cau_hoi_id   BIGINT      NOT NULL REFERENCES cau_hoi(id) ON DELETE CASCADE,
  noi_dung     TEXT        NOT NULL,
  la_dung      SMALLINT    NOT NULL DEFAULT 0,
  tao_luc      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_dap_an_cau_hoi ON dap_an (cau_hoi_id);

-- ============================================================
-- 12. de_thi (exams)
-- ============================================================
CREATE TABLE de_thi (
  id                BIGSERIAL          PRIMARY KEY,
  tieu_de           VARCHAR(255)       NOT NULL,
  mon_hoc_id        BIGINT             NOT NULL REFERENCES mon_hoc(id),
  tao_boi           BIGINT             NOT NULL REFERENCES nguoi_dung(id),
  mo_ta             TEXT               NULL DEFAULT NULL,
  thoi_gian         INT                NOT NULL DEFAULT 60,
  so_cau_hoi        INT                NOT NULL DEFAULT 20,
  diem_dat          INT                NOT NULL DEFAULT 50,
  so_lan_thi        INT                NOT NULL DEFAULT 0,
  loai              loai_de_thi        NOT NULL DEFAULT 'ngau_nhien',
  trang_thai        trang_thai_de_thi  NOT NULL DEFAULT 'dang_mo',
  mo_luc            TIMESTAMPTZ        NULL DEFAULT NULL,
  dong_luc          TIMESTAMPTZ        NULL DEFAULT NULL,
  xao_tron_cau_hoi  SMALLINT           NOT NULL DEFAULT 1,
  xao_tron_dap_an   SMALLINT           NOT NULL DEFAULT 1,
  hien_ket_qua_ngay SMALLINT           NOT NULL DEFAULT 1,
  so_cau_de         INT                NOT NULL DEFAULT 5,
  so_cau_tb         INT                NOT NULL DEFAULT 10,
  so_cau_kho        INT                NOT NULL DEFAULT 5,
  tao_luc           TIMESTAMPTZ        NOT NULL DEFAULT NOW(),
  cap_nhat_luc      TIMESTAMPTZ        NOT NULL DEFAULT NOW(),
  xoa_luc           TIMESTAMPTZ        NULL DEFAULT NULL
);
CREATE INDEX idx_de_thi_mon_hoc    ON de_thi (mon_hoc_id);
CREATE INDEX idx_de_thi_tao_boi    ON de_thi (tao_boi);
CREATE INDEX idx_de_thi_trang_thai ON de_thi (trang_thai);

-- ============================================================
-- 13. de_thi_cau_hoi (exam_questions)
-- ============================================================
CREATE TABLE de_thi_cau_hoi (
  id           BIGSERIAL   PRIMARY KEY,
  de_thi_id    BIGINT      NOT NULL REFERENCES de_thi(id)  ON DELETE CASCADE,
  cau_hoi_id   BIGINT      NOT NULL REFERENCES cau_hoi(id) ON DELETE CASCADE,
  thu_tu       INT         NOT NULL DEFAULT 0,
  tao_luc      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (de_thi_id, cau_hoi_id)
);
CREATE INDEX idx_dtch_de_thi  ON de_thi_cau_hoi (de_thi_id);
CREATE INDEX idx_dtch_cau_hoi ON de_thi_cau_hoi (cau_hoi_id);

-- ============================================================
-- 14. luot_thi (exam_attempts)
-- ============================================================
CREATE TABLE luot_thi (
  id             BIGSERIAL           PRIMARY KEY,
  de_thi_id      BIGINT              NOT NULL REFERENCES de_thi(id),
  nguoi_dung_id  BIGINT              NOT NULL REFERENCES nguoi_dung(id),
  diem_so        DECIMAL(5,2)        NOT NULL DEFAULT 0,
  so_cau_dung    INT                 NOT NULL DEFAULT 0,
  tong_cau       INT                 NOT NULL DEFAULT 0,
  trang_thai     trang_thai_luot_thi NOT NULL DEFAULT 'dang_lam',
  bat_dau_luc    TIMESTAMPTZ         NULL DEFAULT NULL,
  nop_luc        TIMESTAMPTZ         NULL DEFAULT NULL,
  thoi_gian_lam  INT                 NOT NULL DEFAULT 0,
  tao_luc        TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
  cap_nhat_luc   TIMESTAMPTZ         NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_lt_de_thi      ON luot_thi (de_thi_id);
CREATE INDEX idx_lt_nguoi_dung  ON luot_thi (nguoi_dung_id);
CREATE INDEX idx_lt_trang_thai  ON luot_thi (trang_thai);

-- ============================================================
-- 15. chon_dap_an (attempt_answers)
-- ============================================================
CREATE TABLE chon_dap_an (
  id           BIGSERIAL   PRIMARY KEY,
  luot_thi_id  BIGINT      NOT NULL REFERENCES luot_thi(id) ON DELETE CASCADE,
  cau_hoi_id   BIGINT      NOT NULL REFERENCES cau_hoi(id),
  dap_an_id    BIGINT      NULL DEFAULT NULL REFERENCES dap_an(id),
  la_dung      SMALLINT    NOT NULL DEFAULT 0,
  tao_luc      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_cda_luot_thi ON chon_dap_an (luot_thi_id);
CREATE INDEX idx_cda_cau_hoi  ON chon_dap_an (cau_hoi_id);
CREATE INDEX idx_cda_dap_an   ON chon_dap_an (dap_an_id);

-- ============================================================
-- 16. lop_hoc (classes)
-- ============================================================
CREATE TABLE lop_hoc (
  id           BIGSERIAL    PRIMARY KEY,
  ten_lop      VARCHAR(255) NOT NULL,
  ma_lop       VARCHAR(255) NOT NULL UNIQUE,
  giao_vien_id BIGINT       NOT NULL REFERENCES nguoi_dung(id) ON DELETE CASCADE,
  mo_ta        TEXT         NULL DEFAULT NULL,
  hoat_dong    SMALLINT     NOT NULL DEFAULT 1,
  tao_luc      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  cap_nhat_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_lh_giao_vien ON lop_hoc (giao_vien_id);

-- ============================================================
-- 17. lop_hoc_hoc_sinh (class_students)
-- ============================================================
CREATE TABLE lop_hoc_hoc_sinh (
  id           BIGSERIAL   PRIMARY KEY,
  lop_hoc_id   BIGINT      NOT NULL REFERENCES lop_hoc(id)     ON DELETE CASCADE,
  hoc_sinh_id  BIGINT      NOT NULL REFERENCES nguoi_dung(id)  ON DELETE CASCADE,
  tham_gia_luc TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (lop_hoc_id, hoc_sinh_id)
);
CREATE INDEX idx_lhhs_lop_hoc  ON lop_hoc_hoc_sinh (lop_hoc_id);
CREATE INDEX idx_lhhs_hoc_sinh ON lop_hoc_hoc_sinh (hoc_sinh_id);

-- ============================================================
-- 18. lop_hoc_de_thi (class_exams)
-- ============================================================
CREATE TABLE lop_hoc_de_thi (
  id         BIGSERIAL   PRIMARY KEY,
  lop_hoc_id BIGINT      NOT NULL REFERENCES lop_hoc(id) ON DELETE CASCADE,
  de_thi_id  BIGINT      NOT NULL REFERENCES de_thi(id)  ON DELETE CASCADE,
  them_luc   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (lop_hoc_id, de_thi_id)
);
CREATE INDEX idx_lhdt_lop_hoc ON lop_hoc_de_thi (lop_hoc_id);
CREATE INDEX idx_lhdt_de_thi  ON lop_hoc_de_thi (de_thi_id);

-- ============================================================
-- 19. lich_su_migration (migrations)
-- ============================================================
CREATE TABLE lich_su_migration (
  id        SERIAL       PRIMARY KEY,
  migration VARCHAR(255) NOT NULL,
  batch     INT          NOT NULL
);

-- ============================================================
-- 20. bo_nho_dem (cache)
-- ============================================================
CREATE TABLE bo_nho_dem (
  key     VARCHAR(255) NOT NULL PRIMARY KEY,
  value   TEXT         NOT NULL,
  het_han BIGINT       NOT NULL
);

-- ============================================================
-- 21. bo_nho_dem_khoa (cache_locks)
-- ============================================================
CREATE TABLE bo_nho_dem_khoa (
  key        VARCHAR(255) NOT NULL PRIMARY KEY,
  chu_so_huu VARCHAR(255) NOT NULL,
  het_han    BIGINT       NOT NULL
);

-- ============================================================
-- 22. phien_lam_viec (sessions)
-- ============================================================
CREATE TABLE phien_lam_viec (
  id             VARCHAR(255)  NOT NULL PRIMARY KEY,
  nguoi_dung_id  BIGINT        NULL DEFAULT NULL,
  dia_chi_ip     VARCHAR(45)   NULL DEFAULT NULL,
  trinh_duyet    TEXT          NULL DEFAULT NULL,
  du_lieu        TEXT          NOT NULL,
  hoat_dong_cuoi BIGINT        NOT NULL
);
CREATE INDEX idx_plv_nguoi_dung ON phien_lam_viec (nguoi_dung_id);
CREATE INDEX idx_plv_hoat_dong  ON phien_lam_viec (hoat_dong_cuoi);

-- ============================================================
-- 23. hang_doi (jobs)
-- ============================================================
CREATE TABLE hang_doi (
  id           BIGSERIAL    PRIMARY KEY,
  ten_hang     VARCHAR(255) NOT NULL,
  du_lieu      TEXT         NOT NULL,
  so_lan_thu   SMALLINT     NOT NULL,
  giu_luc      BIGINT       NULL DEFAULT NULL,
  san_sang_luc BIGINT       NOT NULL,
  tao_luc      BIGINT       NOT NULL
);
CREATE INDEX idx_hang_doi ON hang_doi (ten_hang);

-- ============================================================
-- 24. hang_doi_that_bai (failed_jobs)
-- ============================================================
CREATE TABLE hang_doi_that_bai (
  id           BIGSERIAL    PRIMARY KEY,
  uuid         VARCHAR(255) NOT NULL UNIQUE,
  ket_noi      TEXT         NOT NULL,
  ten_hang     TEXT         NOT NULL,
  du_lieu      TEXT         NOT NULL,
  loi          TEXT         NOT NULL,
  that_bai_luc TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- SEED: 3 vai trò mặc định
-- ============================================================
INSERT INTO vai_tro (name, guard_name) VALUES
  ('admin',   'web'),
  ('teacher', 'web'),
  ('student', 'web');

-- ============================================================
-- SEED: Tài khoản Admin mặc định
-- Email: admin@luyenthionl.com | Mật khẩu: admin123
-- (Mật khẩu quản lý bởi Supabase Auth, cần tạo trên Auth)
-- ============================================================
INSERT INTO nguoi_dung (ho_ten, email, mat_khau, hoat_dong) VALUES
  ('Admin Luyện Thi', 'admin@luyenthionl.com', '', 1);

INSERT INTO nguoi_dung_co_vai_tro (vai_tro_id, model_type, model_id)
SELECT vr.id, 'App\Models\User', u.id
FROM vai_tro vr
JOIN nguoi_dung u ON u.email = 'admin@luyenthionl.com'
WHERE vr.name = 'admin' AND vr.guard_name = 'web';

-- ============================================================
-- RPC: Leaderboard
-- ============================================================
CREATE OR REPLACE FUNCTION get_leaderboard()
RETURNS TABLE (
  id BIGINT,
  name VARCHAR,
  average_score NUMERIC,
  total_exams BIGINT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    lt.nguoi_dung_id as id,
    nd.ho_ten as name,
    AVG(lt.diem_so) as average_score,
    COUNT(lt.id) as total_exams
  FROM luot_thi lt
  JOIN nguoi_dung nd ON nd.id = lt.nguoi_dung_id
  WHERE lt.trang_thai = 'da_nop'
  GROUP BY lt.nguoi_dung_id, nd.ho_ten
  ORDER BY average_score DESC
  LIMIT 100;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- TẮT RLS để Flutter truy cập được
-- ============================================================
ALTER TABLE nguoi_dung            DISABLE ROW LEVEL SECURITY;
ALTER TABLE vai_tro               DISABLE ROW LEVEL SECURITY;
ALTER TABLE quyen_han             DISABLE ROW LEVEL SECURITY;
ALTER TABLE nguoi_dung_co_vai_tro DISABLE ROW LEVEL SECURITY;
ALTER TABLE nguoi_dung_co_quyen   DISABLE ROW LEVEL SECURITY;
ALTER TABLE vai_tro_co_quyen      DISABLE ROW LEVEL SECURITY;
ALTER TABLE mon_hoc               DISABLE ROW LEVEL SECURITY;
ALTER TABLE chuong                DISABLE ROW LEVEL SECURITY;
ALTER TABLE cau_hoi               DISABLE ROW LEVEL SECURITY;
ALTER TABLE dap_an                DISABLE ROW LEVEL SECURITY;
ALTER TABLE de_thi                DISABLE ROW LEVEL SECURITY;
ALTER TABLE de_thi_cau_hoi        DISABLE ROW LEVEL SECURITY;
ALTER TABLE luot_thi              DISABLE ROW LEVEL SECURITY;
ALTER TABLE chon_dap_an           DISABLE ROW LEVEL SECURITY;
ALTER TABLE lop_hoc               DISABLE ROW LEVEL SECURITY;
ALTER TABLE lop_hoc_hoc_sinh      DISABLE ROW LEVEL SECURITY;
ALTER TABLE lop_hoc_de_thi        DISABLE ROW LEVEL SECURITY;
