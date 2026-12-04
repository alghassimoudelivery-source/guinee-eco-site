import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'newsletters_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'subscription_screen.dart';

/// Compte : profil, abonnement, raccourcis, connexion.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compte'),
        actions: [IconButton(tooltip: 'Paramètres', icon: const Icon(Icons.settings_outlined), onPressed: () => push(context, const SettingsScreen()))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
        children: [
          if (!app.loggedIn)
            GeCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Bienvenue sur Guinée Eco', style: TS.headline(context, 27)),
                  const SizedBox(height: 8),
                  Text('Connectez-vous pour retrouver vos articles, vos newsletters et votre abonnement sur tous vos appareils.', style: TS.excerpt(context)),
                  const SizedBox(height: 18),
                  FilledButton(onPressed: () => push(context, const LoginScreen()), child: const Text('Se connecter')),
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: () => push(context, const RegisterScreen()), child: const Text('Créer un compte gratuit')),
                ],
              ),
            )
          else ...[
            GeCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: context.pal.accent,
                    child: Text(
                      app.userName!.characters.first.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.userName!, style: TS.title(context, 20)),
                        Text(app.userEmail!, style: TS.meta(context)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: app.subscribed ? context.pal.card : (context.isDark ? const Color(0xFF13244F) : GE.blue), borderRadius: rCard),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.subscribed ? 'Abonnement actif' : 'Vous n\'êtes pas abonné',
                        style: TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 16, color: app.subscribed ? context.pal.ink : Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.subscribed ? 'Accès illimité à tous les articles' : 'Débloquez les articles réservés aux abonnés',
                        style: TextStyle(fontSize: 13.5, color: app.subscribed ? context.pal.mute : const Color(0xFFDCE3F7)),
                      ),
                    ],
                  ),
                ),
                if (!app.subscribed) SubscribeButton(compact: true, onBlue: true, onPressed: () => push(context, const SubscriptionScreen())) else Icon(Icons.verified, color: context.pal.accent),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardGroup([
            _Item(
              Icons.mail_outline,
              'Mes newsletters',
              '${app.newsletters.length} lettre${app.newsletters.length > 1 ? 's' : ''} suivie${app.newsletters.length > 1 ? 's' : ''}',
              () => push(context, const NewslettersScreen()),
            ),
            _Item(Icons.notifications_none, 'Notifications', 'Alertes et réglages', () => push(context, const NotificationsScreen())),
            _Item(Icons.workspace_premium_outlined, 'Abonnement', app.subscribed ? 'Gérer mon offre' : 'Découvrir les offres', () => push(context, const SubscriptionScreen())),
            _Item(Icons.settings_outlined, 'Paramètres', 'Thème, taille du texte, hors ligne', () => push(context, const SettingsScreen())),
            _Item(Icons.support_agent, 'Nous contacter', AppConfig.contactEmail, () => openLink(context, 'mailto:${AppConfig.contactEmail}')),
          ]),
          if (app.loggedIn) ...[const SizedBox(height: 18), OutlinedButton(onPressed: app.signOut, child: const Text('Se déconnecter'))],
          const SizedBox(height: 16),
          GeCard(
            child: Column(
              children: [
                Text('Suivez Guinée Eco', style: TS.section(context).copyWith(fontSize: 17)),
                const SizedBox(height: 10),
                const SocialRow(),
                const MadeBy(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  const _Item(this.icon, this.title, this.sub, this.onTap);
  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconBubble(icon),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(sub, style: TS.meta(context)),
    trailing: Icon(Icons.chevron_right, color: context.pal.mute),
    onTap: onTap,
  );
}

/// Connexion (démonstration : aucun serveur n'est contacté).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool hide = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const GeLogo(height: 24)),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text('Se connecter', style: TS.headline(context, 30)),
          const SizedBox(height: 20),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Adresse e-mail'),
            validator: _email,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: pass,
            obscureText: hide,
            decoration: InputDecoration(
              labelText: 'Mot de passe',
              suffixIcon: IconButton(
                tooltip: hide ? 'Afficher' : 'Masquer',
                icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => hide = !hide),
              ),
            ),
            validator: (v) => (v ?? '').length < 6 ? '6 caractères minimum' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => push(context, const ForgotScreen()),
              child: Text('Mot de passe oublié ?', style: TextStyle(color: context.pal.accent)),
            ),
          ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              context.appRead.signIn(email.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vous êtes connecté')));
            },
            child: const Text('Se connecter'),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: Divider(color: context.pal.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('ou', style: TS.meta(context)),
              ),
              Expanded(child: Divider(color: context.pal.line)),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _soon(context, 'Google'),
            icon: const Text(
              'G',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF4285F4)),
            ),
            label: const Text('Continuer avec Google'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: () => _soon(context, 'Facebook'), icon: const SocialIcon('facebook', size: 18), label: const Text('Continuer avec Facebook')),
          const SizedBox(height: 22),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: Text(
                'Pas encore de compte ? Créer un compte',
                style: TextStyle(color: context.pal.ink, decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void _soon(BuildContext c, String p) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Connexion $p : à activer avec les identifiants de Guinée Eco')));

String? _email(String? v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Adresse e-mail invalide';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  bool terms = false, nl = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const GeLogo(height: 24)),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text('Créer un compte', style: TS.headline(context, 30)),
          const SizedBox(height: 8),
          Text('Gratuit : enregistrez vos articles et recevez nos newsletters.', style: TS.excerpt(context)),
          const SizedBox(height: 20),
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Prénom et nom'),
            validator: (v) => (v ?? '').trim().length < 2 ? 'Indiquez votre nom' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Adresse e-mail'),
            validator: _email,
          ),
          const SizedBox(height: 14),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe (8 caractères minimum)'),
            validator: (v) => (v ?? '').length < 8 ? '8 caractères minimum' : null,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: nl,
            onChanged: (v) => setState(() => nl = v!),
            title: const Text('Recevoir La lettre du matin'),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: terms,
            onChanged: (v) => setState(() => terms = v!),
            title: const Text('J\'accepte les conditions d\'utilisation et la politique de confidentialité'),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              if (!terms) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez accepter les conditions')));
                return;
              }
              context.appRead.signIn(email.text.trim(), name: name.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte créé, bienvenue !')));
            },
            child: const Text('Créer mon compte'),
          ),
        ],
      ),
    ),
  );
}

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final form = GlobalKey<FormState>();
  bool sent = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mot de passe oublié')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text(sent ? 'Demande enregistrée' : 'Réinitialiser le mot de passe', style: TS.headline(context, 26)),
          const SizedBox(height: 10),
          Text(
            sent ? 'Si un compte existe pour cette adresse, un lien de réinitialisation sera envoyé dès que le service sera branché au site.' : 'Indiquez l\'adresse e-mail de votre compte.',
            style: TS.excerpt(context),
          ),
          if (!sent) ...[
            const SizedBox(height: 18),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Adresse e-mail'),
              validator: _email,
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: () => form.currentState!.validate() ? setState(() => sent = true) : null, child: const Text('Envoyer le lien')),
          ],
        ],
      ),
    ),
  );
}
