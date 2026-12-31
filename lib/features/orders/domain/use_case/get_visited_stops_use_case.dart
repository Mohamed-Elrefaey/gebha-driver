import 'package:gebha_driver/features/orders/domain/repo/visited_stops_interface.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetVisitedStopsUseCase {
  const GetVisitedStopsUseCase(this._stops);

  final VisitedStops _stops;

  Future<List<String>> call(String orderId) => _stops.read(orderId);
}
