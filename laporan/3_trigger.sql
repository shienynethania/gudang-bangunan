
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `TRG_BEFORE_INSERT_BARANG` BEFORE INSERT ON `barang` FOR EACH ROW BEGIN
    DECLARE V_NOMOR INT;

    SELECT COALESCE(MAX(NOMOR_TERAKHIR), 0) + 1 INTO V_NOMOR
    FROM COUNTER_ID WHERE NAMA_TABEL = 'BARANG';

    SET NEW.IDBARANG = V_NOMOR;

    INSERT INTO COUNTER_ID (NAMA_TABEL, NOMOR_TERAKHIR) VALUES ('BARANG', V_NOMOR)
    ON DUPLICATE KEY UPDATE NOMOR_TERAKHIR = V_NOMOR;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `TRG_AFTER_INSERT_DETAIL_PENERIMAAN` AFTER INSERT ON `detail_penerimaan` FOR EACH ROW BEGIN
    DECLARE V_STOK_LAMA    INT;
    DECLARE V_IDPENGADAAN  BIGINT;
    DECLARE V_MASIH_KURANG INT;

    -- 1. stok terakhir barang ini (0 kalau belum ada riwayat)
    SET V_STOK_LAMA = COALESCE((SELECT STOK FROM KARTU_STOK
                                WHERE IDBARANG = NEW.BARANG_IDBARANG
                                ORDER BY IDKARTU_STOK DESC LIMIT 1), 0);

    -- 2. catat barang masuk di kartu stok
    INSERT INTO KARTU_STOK (JENIS_TRANSAKSI, MASUK, KELUAR, STOK, IDTRANSAKSI, IDBARANG)
    VALUES ('P', NEW.JUMLAH_TERIMA, 0, V_STOK_LAMA + NEW.JUMLAH_TERIMA,
            NEW.IDPENERIMAAN, NEW.BARANG_IDBARANG);

    -- 3. harga master barang mengikuti harga penerimaan terbaru
    UPDATE BARANG
    SET HARGA = NEW.HARGA_SATUAN_TERIMA
    WHERE IDBARANG = NEW.BARANG_IDBARANG;

    -- 4. cek selisih pesanan vs diterima
    SET V_IDPENGADAAN  = (SELECT IDPENGADAAN FROM PENERIMAAN WHERE IDPENERIMAAN = NEW.IDPENERIMAAN);
    SET V_MASIH_KURANG = (SELECT COUNT(*) FROM V_PENGADAAN_SISA
                          WHERE IDPENGADAAN = V_IDPENGADAAN AND SISA > 0);

    -- 5. kalau tidak ada yang kurang, semua jadi tuntas
    IF V_MASIH_KURANG = 0 THEN
        UPDATE PENERIMAAN SET STATUS = 'T' WHERE IDPENERIMAAN > 0 AND IDPENGADAAN = V_IDPENGADAAN;
        UPDATE PENGADAAN  SET STATUS = 'T' WHERE IDPENGADAAN = V_IDPENGADAAN;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `TRG_AFTER_INSERT_DETAIL_PENJUALAN` AFTER INSERT ON `detail_penjualan` FOR EACH ROW BEGIN
    DECLARE V_STOK_LAMA INT;

    SET V_STOK_LAMA = COALESCE((SELECT STOK FROM KARTU_STOK
                                WHERE IDBARANG = NEW.IDBARANG
                                ORDER BY IDKARTU_STOK DESC LIMIT 1), 0);

    INSERT INTO KARTU_STOK (JENIS_TRANSAKSI, MASUK, KELUAR, STOK, IDTRANSAKSI, IDBARANG)
    VALUES ('J', 0, NEW.JUMLAH, V_STOK_LAMA - NEW.JUMLAH,
            NEW.PENJUALAN_IDPENJUALAN, NEW.IDBARANG);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

