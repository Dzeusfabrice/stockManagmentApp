import 'package:flutter/material.dart';
import '../../models/stock_move_model.dart';
import '../../core/utils/formatters.dart';

class StockMoveItem extends StatelessWidget {
  final StockMoveModel move;

  const StockMoveItem({super.key, required this.move});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: move.type == 'IN' ? Colors.green : Colors.red,
          child: Icon(
            move.type == 'IN' ? Icons.add : Icons.remove,
            color: Colors.white,
          ),
        ),
        title: Text(
          move.productName ??
              (move.productId != null
                  ? 'Produit #${move.productId}'
                  : 'Produit inconnu'),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quantité: ${move.quantity}'),
            if (move.note != null && move.note!.isNotEmpty) Text(move.note!),
            Text(Formatters.formatDateTime(move.createdAt)),
          ],
        ),
        trailing: Chip(
          label: Text(move.type == 'IN' ? 'Entrée' : 'Sortie'),
          backgroundColor: move.type == 'IN' ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
