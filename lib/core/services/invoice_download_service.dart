import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class InvoiceDownloadService {
  static const String _folderName = 'Basilo Store';

  /// Récupère le dossier Download/Basilo Store
  static Future<Directory> getInvoiceFolder() async {
    Directory? downloadDir;

    if (Platform.isAndroid) {
      downloadDir = Directory('/storage/emulated/0/Download');
    } else {
      downloadDir = await getApplicationDocumentsDirectory();
    }

    final invoiceDir = Directory('${downloadDir.path}/$_folderName');

    if (!await invoiceDir.exists()) {
      await invoiceDir.create(recursive: true);
    }

    return invoiceDir;
  }

  static String generateInvoiceFileName(int saleId) {
    final now = DateTime.now();
    final dateFormat = DateFormat('yyyyMMdd_HHmmss');
    return 'facture_${dateFormat.format(now)}_$saleId.pdf';
  }

  static Future<String> saveInvoice({
    required Uint8List invoiceData,
    required int saleId,
  }) async {
    final dir = await getInvoiceFolder();
    final fileName = generateInvoiceFileName(saleId);
    final filePath = '${dir.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(invoiceData);

    return filePath;
  }
}