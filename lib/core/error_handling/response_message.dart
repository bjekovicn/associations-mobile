enum ResponseMessage {
  success,
  noContent,
  badRequest,
  unauthorized,
  forbidden,
  internalServerError,
  notFound,
  connectTimeout,
  cancel,
  receiveTimeout,
  sendTimeout,
  cacheError,
  noInternetConnection,
  defaultError,
  connectionError,
}

extension ResponseMessageExtension on ResponseMessage {
  String get localized {
    switch (this) {
      case ResponseMessage.success:
        return 'Uspeh';

      case ResponseMessage.noContent:
        return 'Trenutno nema dostupnog sadržaja. Molimo pokušajte ponovo kasnije.';

      case ResponseMessage.badRequest:
        return 'Došlo je do problema sa zahtevom koji ste poslali. Molimo vas da proverite informacije i pokušate ponovo.';

      case ResponseMessage.unauthorized:
        return 'Morate biti prijavljeni da biste izvršili ovu radnju. Molimo vas da se prijavite i pokušate ponovo.';

      case ResponseMessage.forbidden:
        return 'Nemate dozvolu za pristup ovom resursu. Molimo vas da kontaktirate podršku ako mislite da je ovo greška.';

      case ResponseMessage.internalServerError:
        return 'Nešto nije u redu na našoj strani. Molimo vas da pokušate ponovo kasnije ili kontaktirate podršku ako problem potraje.';

      case ResponseMessage.notFound:
        return 'Resurs koji tražite nije pronađen. Možda je premešten ili obrisan...';

      case ResponseMessage.connectTimeout:
        return 'Zahtev je trajao predugo da bi se završio. Molimo vas da proverite vašu internet konekciju i pokušate ponovo.';

      case ResponseMessage.cancel:
        return 'Došlo je do greške prilikom obrade vašeg zahteva. Molimo vas da pokušate ponovo kasnije.';

      case ResponseMessage.receiveTimeout:
        return 'Zahtev je trajao predugo da bi se završio. Molimo vas da proverite vašu internet konekciju i pokušate ponovo.';

      case ResponseMessage.sendTimeout:
        return 'Zahtev je trajao predugo da bi se završio. Molimo vas da proverite vašu internet konekciju i pokušate ponovo.';

      case ResponseMessage.cacheError:
        return 'Došlo je do problema prilikom preuzimanja keširanih podataka. Molimo vas da osvežite stranicu ili pokušate ponovo.';

      case ResponseMessage.noInternetConnection:
        return 'Izgleda da ste offline. Molimo vas da proverite vašu internet konekciju i pokušate ponovo.';

      case ResponseMessage.defaultError:
        return 'Došlo je do greške prilikom obrade vašeg zahteva. Molimo vas da pokušate ponovo kasnije.';

      case ResponseMessage.connectionError:
        return 'Izgleda da ste offline. Molimo vas da proverite vašu internet konekciju i pokušate ponovo.';
    }
  }
}
