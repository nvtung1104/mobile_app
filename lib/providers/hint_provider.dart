import 'package:flutter/foundation.dart';

class HintProvider extends ChangeNotifier {
  bool _hintsEnabled = true;
  
  bool get hintsEnabled => _hintsEnabled;
  
  void toggleHints() {
    _hintsEnabled = !_hintsEnabled;
    notifyListeners();
  }
  
  void enableHints() {
    _hintsEnabled = true;
    notifyListeners();
  }
  
  void disableHints() {
    _hintsEnabled = false;
    notifyListeners();
  }
}
