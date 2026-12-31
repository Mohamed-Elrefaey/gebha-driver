import 'package:gebha_driver/features/orders/domain/repo/visited_stops_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class SaveVisitedStopsUseCase {
  const SaveVisitedStopsUseCase(this._stops);

  final VisitedStops _stops;

  /// An empty list forgets the order.
  Future<void> call(String orderId, List<String> stopIds) =>
      _stops.save(orderId, stopIds);
}
