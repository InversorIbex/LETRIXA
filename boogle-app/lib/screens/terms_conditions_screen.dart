import 'package:flutter/material.dart';
import '../utils/constants.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Términos y Condiciones'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'Última actualización: 1 de enero de 2026',
              '',
              isDate: true,
            ),
            const SizedBox(height: 24),
            
            _buildSection(
              '1. Aceptación de los términos',
              '''Al descargar, instalar o usar LETRIXA, aceptas estos Términos y Condiciones. Si no estás de acuerdo, por favor no uses la aplicación.

Estos términos constituyen un acuerdo legal entre tú (el "Usuario") y LETRIXA (la "Aplicación").''',
            ),
            
            _buildSection(
              '2. Descripción del servicio',
              '''LETRIXA es un juego de palabras gratuito que ofrece:

- Modo Práctica individual
- Modo Multijugador en tiempo real
- Reto Diario
- Sistema de logros y estadísticas
- Soporte para español, inglés y francés

La aplicación se proporciona "tal cual" y nos reservamos el derecho de modificar, suspender o descontinuar cualquier aspecto del servicio en cualquier momento.''',
            ),
            
            _buildSection(
              '3. Uso permitido',
              '''**Está permitido:**
✅ Jugar de forma individual o con amigos
✅ Compartir tus resultados en redes sociales
✅ Usar la app en múltiples dispositivos (tus datos son locales)
✅ Participar en el reto diario

**NO está permitido:**
❌ Usar bots o herramientas automáticas
❌ Intentar hackear o explotar vulnerabilidades
❌ Compartir contenido ofensivo usando las funciones de compartir
❌ Suplantar la identidad de otros jugadores
❌ Vender o transferir tu cuenta (no hay cuentas, pero aplica a datos)''',
            ),
            
            _buildSection(
              '4. Propiedad intelectual',
              '''Todos los derechos de LETRIXA, incluyendo:

- Diseño de la aplicación
- Código fuente
- Logotipos y gráficos
- Nombre "LETRIXA"
- Mecánicas del juego

Son propiedad del desarrollador (Manuel López) y están protegidos por leyes de propiedad intelectual.

**Diccionarios de palabras:**
Los diccionarios utilizados provienen de fuentes públicas y de código abierto.''',
            ),
            
            _buildSection(
              '5. Contenido del usuario',
              '''**Resultados compartidos:**
Al compartir tus resultados del Reto Diario:
- Conservas todos los derechos sobre tu contenido
- Nos otorgas permiso para mostrar estadísticas anónimas
- Eres responsable del contenido que compartes

No somos responsables de cómo las redes sociales usen tu contenido compartido.''',
            ),
            
            _buildSection(
              '6. Modo Multijugador',
              '''**Reglas del multijugador:**
- Sé respetuoso con otros jugadores
- No uses nombres ofensivos
- Las salas de juego expiran después de 24 horas de inactividad
- No garantizamos disponibilidad 100% del servidor

**Conducta prohibida:**
- Lenguaje ofensivo en nombres de usuario
- Intentos de interrumpir partidas de otros
- Uso de exploits o hacks''',
            ),
            
            _buildSection(
              '7. Limitación de responsabilidad',
              '''LETRIXA se proporciona "TAL CUAL" sin garantías de ningún tipo.

**NO somos responsables de:**
- Pérdida de datos debido a desinstalación
- Interrupciones del servicio multijugador
- Incompatibilidades con ciertos dispositivos
- Pérdida de rachas o estadísticas por errores técnicos
- Daños indirectos o consecuentes

**Uso bajo tu propio riesgo:**
Usas la app bajo tu propio riesgo. No garantizamos que esté libre de errores o interrupciones.''',
            ),
            
            _buildSection(
              '8. Privacidad',
              '''Tu privacidad es importante. Lee nuestra Política de Privacidad completa para entender:
- Qué datos recopilamos
- Cómo los usamos
- Tus derechos bajo GDPR

La Política de Privacidad forma parte integral de estos Términos.''',
            ),
            
            _buildSection(
              '9. Modificaciones',
              '''Nos reservamos el derecho de modificar estos Términos en cualquier momento.

**Te notificaremos de cambios importantes mediante:**
- Aviso en la app
- Correo electrónico (si proporcionas uno)
- Actualización de la fecha "Última actualización"

El uso continuado de la app después de cambios constituye aceptación de los nuevos términos.''',
            ),
            
            _buildSection(
              '10. Terminación',
              '''Puedes dejar de usar LETRIXA en cualquier momento desinstalando la app.

Nosotros podemos:
- Suspender tu acceso si violas estos términos
- Descontinuar el servicio con aviso previo
- Eliminar datos de partidas multijugador inactivas (>24h)

**Al desinstalar:**
- Se eliminan todos tus datos locales
- Pierdes acceso a tus estadísticas y logros
- Las salas multijugador que creaste expiran''',
            ),
            
            _buildSection(
              '11. Resolución de disputas',
              '''**Ley aplicable:**
Estos términos se rigen por las leyes de España.

**Jurisdicción:**
Cualquier disputa se resolverá en los tribunales de Ponferrada, España.

**Mediación:**
Antes de acudir a tribunales, intentaremos resolver disputas mediante mediación de buena fe.''',
            ),
            
            _buildSection(
              '12. Separabilidad',
              '''Si alguna parte de estos Términos se considera inválida o inaplicable, el resto permanece en pleno vigor y efecto.''',
            ),
            
            _buildSection(
              '13. Contacto',
              '''Para preguntas sobre estos Términos y Condiciones:

📧 Email: letrixagame@gmail.com
🌐 Web: www.letrixagame.com (próximamente)

Desarrollador: Manuel López
Ubicación: Ponferrada, España
Versión de términos: 1.0.0''',
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, {bool isDate = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isDate ? 14 : 18,
            fontWeight: FontWeight.bold,
            color: isDate ? Colors.grey.shade700 : const Color(0xFF2D3748), // 🔧 OSCURO
          ),
        ),
        if (content.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF4A5568), // 🔧 GRIS OSCURO (legible)
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}