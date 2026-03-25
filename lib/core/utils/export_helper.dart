import 'dart:io';
import 'package:csv/csv.dart' as csv_lib;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:invento/features/inventory/domain/product.dart';

class ExportHelper {
  static Future<void> exportInventoryToCsv(List<Product> products) async {
    List<List<dynamic>> rows = [];
    
    // Header
    rows.add([
      'ID',
      'Name',
      'SKU',
      'Category',
      'Price',
      'Quantity',
      'Min Quantity',
      'Last Updated'
    ]);

    // Data
    for (var p in products) {
      rows.add([
        p.id,
        p.name,
        p.sku,
        p.category,
        p.price,
        p.quantity,
        p.minQuantity,
        p.updatedAt.toIso8601String()
      ]);
    }

    final encodedCsv = csv_lib.csv.encode(rows);
    
    final directory = await getTemporaryDirectory();
    final path = "${directory.path}/inventory_export_${DateTime.now().millisecondsSinceEpoch}.csv";
    final file = File(path);
    
    await file.writeAsString(encodedCsv);
    
    // ignore: deprecated_member_use
    await Share.shareXFiles([XFile(path)], subject: 'Invento Inventory Export');
  }

  static Future<List<Product>?> importInventoryFromCsv() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        final inputString = await File(result.files.single.path!).readAsString();
        final fields = csv_lib.csv.decode(inputString);

        if (fields.isEmpty || fields.length < 2) return null; // Need headers and at least one data row

        List<Product> importedProducts = [];
        
        // Skip header row (index 0)
        for (int i = 1; i < fields.length; i++) {
          final row = fields[i];
          if (row.length >= 7) {
            importedProducts.add(Product(
              id: row[0].toString(), // Ensure ID is string
              name: row[1].toString(),
              sku: row[2].toString(),
              category: row[3].toString(),
              price: double.tryParse(row[4].toString()) ?? 0.0,
              quantity: int.tryParse(row[5].toString()) ?? 0,
              minQuantity: int.tryParse(row[6].toString()) ?? 0,
              description: '',
              updatedAt: DateTime.now(), // Use current time for import
            ));
          }
        }
        return importedProducts;
      }
    } catch (e) {
      // Ignored or logged properly in a real app
    }
    return null;
  }
}
