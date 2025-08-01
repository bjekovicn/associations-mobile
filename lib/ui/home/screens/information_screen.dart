import 'package:flutter/material.dart';

import '/di.dart';
import '/gen/assets.gen.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/styled_button.dart';
import '/app/associations/domain/repositories/associations_repository.dart';

class InformationScreen extends StatefulWidget {
  const InformationScreen({super.key});

  @override
  State<InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<InformationScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_controller.text.isEmpty) return;

    final repository = getIt<AssociationsRepository>();
    final result = await repository.addAssociationReport(
      2001,
      _controller.text,
    );

    result.fold(
      (failure) {
        Navigator.of(context).pop();
        context.sm.showSnackBar(
          const SnackBar(
            content: Text('Došlo je do greške pri slanju prijave'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      (success) {
        _controller.clear();
        context.sm.showSnackBar(
          const SnackBar(
            content: Text('Uspešno poslato.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Color(0xffead39d),
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(Assets.image.background.path),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  'Podeli sa nama svoje mišljenje o Asocijacijama!',
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Tvoj glas je veoma bitan za nas!',
                  textAlign: TextAlign.start,
                  style: context.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Želimo da igranje Asocijacija bude najbolje moguće iskustvo za tebe i tvoje društvo. Zato nam je tvoje iskreno mišljenje izuzetno važno!',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Text(
                  'Šta sve možeš da nam predložiš?',
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bilo da je reč o dodavanju novih kategorija, poboljšanju postojećih pojmova iz kategorija, ispravkama, ili idejama za skroz nove funkcije – pažljivo te slušamo!',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium!,
                ),
                const SizedBox(height: 30),
                TextField(
                  maxLines: 6,
                  controller: _controller,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    hintText:
                        'Opiši svoj predlog, problem ili možda uputi konstruktivnu kritiku - na primer: "Dodajte novu kategoriju Poznaze ličnosti..."',
                    hintStyle: TextStyle(
                      fontSize: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    final isEmpty = value.text.isEmpty;
                    return StyledButton(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onTap: isEmpty ? null : _submit,
                      disabled: isEmpty,
                      child: Text(
                        'Pošalji predlog',
                        style: context.textTheme.titleMedium!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
