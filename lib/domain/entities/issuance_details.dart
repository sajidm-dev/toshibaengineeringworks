import 'package:tew/domain/entities/issuance.dart';
import 'package:tew/domain/entities/issuance_item_details.dart';

class IssuanceDetails {
  final Issuance issuance;
  final IssuanceTargetType targetType;
  final dynamic target; // machine or department
  final List<IssuanceItemDetails> items;

  const IssuanceDetails({
    required this.issuance,
    required this.targetType,
    required this.target,
    required this.items,
  });
}
