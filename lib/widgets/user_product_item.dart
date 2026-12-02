
import 'package:flutter/material.dart';

import '../models/product.dart';

class UserProductItem extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const UserProductItem({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),

        // Fotografía del automóvil.
        leading: ClipOval(
          child: Image.network(
            product.imageUrl01,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 48,
                height: 48,
                color: Colors.grey.shade200,
                child: const Icon(
                  Icons.directions_car,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),

        // Nombre y precio del automóvil.
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          product.price,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Botones de administración.
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Editar automóvil',
              icon: const Icon(Icons.edit),
              color: Colors.red,
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Eliminar automóvil',
              icon: const Icon(Icons.delete),
              color: Theme.of(context).colorScheme.error,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
