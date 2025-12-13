import 'package:flutter/material.dart';

import '../data/offer_repository.dart';
import '../models/offer.dart';

class OfferViewModel extends ChangeNotifier {
  OfferViewModel(this._repository);

  final OfferRepository _repository;

  bool isLoading = false;
  String? error;
  List<Offer> offers = [];

  Future<void> loadOffers() async {
    isLoading = true;
    notifyListeners();
    try {
      offers = await _repository.fetchOffers();
      error = null;
    } catch (e) {
      error = 'Erreur lors du chargement : $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveOffer(Offer offer) async {
    await _repository.upsertOffer(offer);
    await loadOffers();
  }

  Future<void> toggleOffer(String id, bool active) async {
    final current = offers.firstWhere((o) => o.id == id);
    await _repository.upsertOffer(current.copyWith(active: active));
    await loadOffers();
  }

  Future<void> deleteOffer(String id) async {
    await _repository.deleteOffer(id);
    await loadOffers();
  }
}

