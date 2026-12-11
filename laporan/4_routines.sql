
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
/*!50003 DROP FUNCTION IF EXISTS `FN_HARGA_BELI_TERAKHIR` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `FN_HARGA_BELI_TERAKHIR`(P_IDVENDOR INT, P_IDBARANG INT) RETURNS int
    READS SQL DATA
BEGIN
    DECLARE V_HARGA INT;

    SET V_HARGA = (SELECT DP.HARGA_SATUAN_TERIMA
                   FROM DETAIL_PENERIMAAN DP
                   JOIN PENERIMAAN PN ON DP.IDPENERIMAAN = PN.IDPENERIMAAN
                   JOIN PENGADAAN PG ON PN.IDPENGADAAN = PG.IDPENGADAAN
                   WHERE PG.VENDOR_IDVENDOR = P_IDVENDOR
                     AND DP.BARANG_IDBARANG = P_IDBARANG
                   ORDER BY DP.IDDETAIL_PENERIMAAN DESC
                   LIMIT 1);

    IF V_HARGA IS NULL THEN
        SET V_HARGA = (SELECT HARGA FROM BARANG WHERE IDBARANG = P_IDBARANG);
    END IF;

    RETURN V_HARGA;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `FN_HARGA_JUAL` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `FN_HARGA_JUAL`(P_HARGA INT) RETURNS int
    READS SQL DATA
BEGIN
    DECLARE V_PERSEN DOUBLE DEFAULT 0;

    -- KALAU TIDAK ADA MARGIN AKTIF HASILNYA 0. KALAU ADA 2 MARGIN AKTIF MYSQL MENOLAK (ERROR)
    SELECT COALESCE((SELECT PERSEN FROM MARGIN_PENJUALAN WHERE STATUS = 1), 0)
    INTO V_PERSEN;

    RETURN ROUND(P_HARGA + (P_HARGA * V_PERSEN / 100));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `FN_HARGA_TERIMA_TERAKHIR` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `FN_HARGA_TERIMA_TERAKHIR`(P_IDBARANG INT) RETURNS int
    READS SQL DATA
BEGIN
    DECLARE V_HARGA INT;

    SET V_HARGA = (SELECT HARGA_SATUAN_TERIMA
                   FROM DETAIL_PENERIMAAN
                   WHERE BARANG_IDBARANG = P_IDBARANG
                   ORDER BY IDDETAIL_PENERIMAAN DESC
                   LIMIT 1);

    IF V_HARGA IS NULL THEN
        SET V_HARGA = (SELECT HARGA FROM BARANG WHERE IDBARANG = P_IDBARANG);
    END IF;

    RETURN V_HARGA;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_hitung_ppn` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_hitung_ppn`(p_subtotal INT) RETURNS int
    DETERMINISTIC
BEGIN
    RETURN ROUND(p_subtotal * 10 / 100);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_AKTIFKAN_MARGIN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_AKTIFKAN_MARGIN`(IN P_ID INT)
BEGIN
    UPDATE MARGIN_PENJUALAN
    SET STATUS = IF(IDMARGIN_PENJUALAN = P_ID, 1, 0)
    WHERE IDMARGIN_PENJUALAN > 0;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_tambah_barang` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_tambah_barang`(
    IN p_jenis    CHAR(1),
    IN p_nama     VARCHAR(45),
    IN p_idsatuan INT,
    IN p_harga    INT,
    IN p_status   TINYINT,
    IN p_idvendor INT
)
BEGIN
    INSERT INTO barang (jenis, nama, idsatuan, status, harga, idvendor)
    VALUES (p_jenis, p_nama, p_idsatuan, p_status, p_harga, p_idvendor);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_DETAIL_PENERIMAAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_DETAIL_PENERIMAAN`(
    IN P_IDPENERIMAAN BIGINT,
    IN P_IDBARANG INT,
    IN P_JUMLAH INT,
    IN P_HARGA INT
)
BEGIN
    INSERT INTO DETAIL_PENERIMAAN (IDPENERIMAAN, BARANG_IDBARANG, JUMLAH_TERIMA, HARGA_SATUAN_TERIMA, SUB_TOTAL_TERIMA)
    VALUES (P_IDPENERIMAAN, P_IDBARANG, P_JUMLAH, P_HARGA, P_HARGA * P_JUMLAH);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_DETAIL_PENGADAAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_DETAIL_PENGADAAN`(IN P_IDPENGADAAN BIGINT, IN P_IDBARANG INT, IN P_JUMLAH INT)
BEGIN
    DECLARE V_IDVENDOR INT;
    DECLARE V_HARGA    INT;
    DECLARE V_SUBTOTAL INT;

    SET V_IDVENDOR = (SELECT VENDOR_IDVENDOR FROM PENGADAAN WHERE IDPENGADAAN = P_IDPENGADAAN);
    SET V_HARGA    = FN_HARGA_BELI_TERAKHIR(V_IDVENDOR, P_IDBARANG);

    INSERT INTO DETAIL_PENGADAAN (HARGA_SATUAN, JUMLAH, SUB_TOTAL, IDBARANG, IDPENGADAAN)
    VALUES (V_HARGA, P_JUMLAH, V_HARGA * P_JUMLAH, P_IDBARANG, P_IDPENGADAAN);

    SET V_SUBTOTAL = (SELECT SUM(SUB_TOTAL) FROM DETAIL_PENGADAAN WHERE IDPENGADAAN = P_IDPENGADAAN);

    UPDATE PENGADAAN
    SET SUBTOTAL_NILAI = V_SUBTOTAL,
        PPN            = FN_HITUNG_PPN(V_SUBTOTAL),
        TOTAL_NILAI    = V_SUBTOTAL + FN_HITUNG_PPN(V_SUBTOTAL)
    WHERE IDPENGADAAN = P_IDPENGADAAN;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_DETAIL_PENJUALAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_DETAIL_PENJUALAN`(IN P_IDPENJUALAN INT, IN P_IDBARANG INT, IN P_JUMLAH INT)
BEGIN
    DECLARE V_PERSEN   DOUBLE;
    DECLARE V_DASAR    INT;
    DECLARE V_HARGA    INT;
    DECLARE V_SUBTOTAL INT;

    SET V_PERSEN = (SELECT M.PERSEN FROM PENJUALAN P
                    JOIN MARGIN_PENJUALAN M ON P.IDMARGIN_PENJUALAN = M.IDMARGIN_PENJUALAN
                    WHERE P.IDPENJUALAN = P_IDPENJUALAN);
    SET V_DASAR  = FN_HARGA_TERIMA_TERAKHIR(P_IDBARANG);
    SET V_HARGA  = ROUND(V_DASAR + (V_DASAR * V_PERSEN / 100));

    INSERT INTO DETAIL_PENJUALAN (HARGA_SATUAN, JUMLAH, SUBTOTAL, PENJUALAN_IDPENJUALAN, IDBARANG)
    VALUES (V_HARGA, P_JUMLAH, V_HARGA * P_JUMLAH, P_IDPENJUALAN, P_IDBARANG);

    SET V_SUBTOTAL = (SELECT SUM(SUBTOTAL) FROM DETAIL_PENJUALAN WHERE PENJUALAN_IDPENJUALAN = P_IDPENJUALAN);

    UPDATE PENJUALAN
    SET SUBTOTAL_NILAI = V_SUBTOTAL,
        PPN            = FN_HITUNG_PPN(V_SUBTOTAL),
        TOTAL_NILAI    = V_SUBTOTAL + FN_HITUNG_PPN(V_SUBTOTAL)
    WHERE IDPENJUALAN = P_IDPENJUALAN;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_MARGIN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_MARGIN`(IN P_PERSEN DOUBLE, IN P_STATUS TINYINT, IN P_IDUSER INT)
BEGIN
    INSERT INTO MARGIN_PENJUALAN (PERSEN, STATUS, IDUSER) VALUES (P_PERSEN, 0, P_IDUSER);
    IF P_STATUS = 1 THEN
        CALL SP_AKTIFKAN_MARGIN(LAST_INSERT_ID());
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_PENERIMAAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_PENERIMAAN`(IN P_IDPENGADAAN BIGINT, IN P_IDUSER INT, OUT P_IDPENERIMAAN BIGINT)
BEGIN
    INSERT INTO PENERIMAAN (STATUS, IDPENGADAAN, IDUSER) VALUES ('P', P_IDPENGADAAN, P_IDUSER);
    SET P_IDPENERIMAAN = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_PENGADAAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_PENGADAAN`(IN P_IDUSER INT, IN P_IDVENDOR INT, OUT P_IDPENGADAAN BIGINT)
BEGIN
    INSERT INTO PENGADAAN (USER_IDUSER, STATUS, VENDOR_IDVENDOR, SUBTOTAL_NILAI, PPN, TOTAL_NILAI)
    VALUES (P_IDUSER, 'P', P_IDVENDOR, 0, 0, 0);
    SET P_IDPENGADAAN = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_TAMBAH_PENJUALAN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TAMBAH_PENJUALAN`(IN P_IDUSER INT, OUT P_IDPENJUALAN INT)
BEGIN
    DECLARE V_IDMARGIN INT;
    SET V_IDMARGIN = (SELECT IDMARGIN_PENJUALAN FROM MARGIN_PENJUALAN WHERE STATUS = 1);

    INSERT INTO PENJUALAN (SUBTOTAL_NILAI, PPN, TOTAL_NILAI, IDUSER, IDMARGIN_PENJUALAN)
    VALUES (0, 0, 0, P_IDUSER, V_IDMARGIN);
    SET P_IDPENJUALAN = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_tambah_satuan` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_tambah_satuan`(
    IN p_nama   VARCHAR(45),
    IN p_status TINYINT
)
BEGIN
    INSERT INTO satuan (nama_satuan, status)
    VALUES (p_nama, p_status);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_tambah_vendor` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_tambah_vendor`(
    IN p_nama   VARCHAR(100),
    IN p_badan  CHAR(1),
    IN p_status CHAR(1)
)
BEGIN
    INSERT INTO vendor (nama_vendor, badan_hukum, status)
    VALUES (p_nama, p_badan, p_status);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SP_UBAH_MARGIN` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_UBAH_MARGIN`(IN P_ID INT, IN P_PERSEN DOUBLE, IN P_STATUS TINYINT, IN P_IDUSER INT)
BEGIN
    UPDATE MARGIN_PENJUALAN SET PERSEN = P_PERSEN, IDUSER = P_IDUSER
    WHERE IDMARGIN_PENJUALAN = P_ID;

    IF P_STATUS = 1 THEN
        CALL SP_AKTIFKAN_MARGIN(P_ID);
    ELSE
        UPDATE MARGIN_PENJUALAN SET STATUS = 0 WHERE IDMARGIN_PENJUALAN = P_ID;
    END IF;
END ;;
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

