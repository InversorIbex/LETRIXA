import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Política de Privacidad'),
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
              '1. Información que recopilamos',
              '''LETRIXA es un juego de palabras que respeta tu privacidad. Recopilamos únicamente la información mínima necesaria para que el juego funcione correctamente:

**Información almacenada localmente en tu dispositivo:**
- Nombre de jugador y avatar seleccionado
- Estadísticas de juego (palabras encontradas, puntuaciones, rachas)
- Logros desbloqueados
- Preferencias de idioma, audio y configuración
- Progreso del tutorial
- Resultados del reto diario

**Información procesada temporalmente:**
- Al jugar en modo multijugador, tu ID de sala y tablero de juego se almacenan temporalmente en nuestro servidor (Supabase) para permitir el juego en tiempo real
- Esta información se elimina automáticamente después de 24 horas de inactividad

**NO recopilamos:**
- Dirección de correo electrónico
- Número de teléfono
- Ubicación GPS precisa
- Datos de contactos
- Información personal identificable''',
            ),
            
            _buildSection(
              '2. Cómo usamos tu información',
              '''Usamos la información recopilada exclusivamente para:

- Proporcionar funcionalidad del juego (guardar progreso, estadísticas)
- Facilitar partidas multijugador en tiempo real
- Recordar tus preferencias de configuración
- Mejorar la experiencia de juego

NO usamos tu información para:
- Publicidad dirigida
- Venta a terceros
- Perfilado de usuario
- Marketing''',
            ),
            
            _buildSection(
              '3. Almacenamiento de datos',
              '''**Almacenamiento local:**
Todos tus datos personales (nombre, estadísticas, logros, preferencias) se almacenan ÚNICAMENTE en tu dispositivo. Si desinstalas la app, estos datos se eliminan.

**Almacenamiento en servidor (Supabase):**
Solo para partidas multijugador:
- ID de sala temporal
- Tablero de juego actual
- Lista de jugadores en la sala
- Estado de la partida

Estos datos se eliminan automáticamente después de 24 horas de inactividad.''',
            ),
            
            _buildSection(
              '4. Compartir información',
              '''NO compartimos, vendemos ni alquilamos tu información personal a terceros.

**Excepción:** Al compartir tus resultados del Reto Diario en redes sociales usando el botón "Compartir", compartes únicamente:
- Tu resultado (número de intentos)
- Patrón de colores (🟩🟨🟥)
- Esta acción es VOLUNTARIA y controlada por ti''',
            ),
            
            _buildSection(
              '5. Servicios de terceros',
              '''LETRIXA utiliza los siguientes servicios de terceros:

**Supabase (Backend para multijugador):**
- Política de privacidad: https://supabase.com/privacy
- Ubicación de servidores: Estados Unidos
- Solo almacena datos temporales de partidas multijugador

**Notificaciones locales:**
- Las notificaciones se generan localmente en tu dispositivo
- No enviamos datos a servidores externos''',
            ),
            
            _buildSection(
              '6. Derechos del usuario (GDPR)',
              '''Si te encuentras en la Unión Europea, tienes los siguientes derechos:

✅ **Derecho de acceso:** Puedes ver todos tus datos en la sección Perfil
✅ **Derecho de rectificación:** Puedes cambiar tu nombre/avatar en Perfil
✅ **Derecho de supresión:** Desinstalar la app elimina todos tus datos locales
✅ **Derecho de portabilidad:** Puedes exportar tus estadísticas (función disponible en Perfil)
✅ **Derecho de oposición:** Puedes desactivar notificaciones en Ajustes

Para ejercer estos derechos o hacer consultas: letrixagame@gmail.com''',
            ),
            
            _buildSection(
              '7. Seguridad',
              '''Tomamos medidas razonables para proteger tu información:

- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Conexión segura (HTTPS) con nuestro servidor
- No almacenamos contraseñas (no hay sistema de login)
- Datos de partidas multijugador cifrados en tránsito''',
            ),
            
            _buildSection(
              '8. Usuarios menores de edad',
              '''LETRIXA es apropiado para todas las edades. No recopilamos intencionalmente información personal de menores de 13 años.

Si eres padre/madre/tutor y crees que tu hijo nos ha proporcionado información personal, contáctanos en letrixagame@gmail.com para eliminarla.''',
            ),
            
            _buildSection(
              '9. Cambios a esta política',
              '''Podemos actualizar esta Política de Privacidad ocasionalmente. Te notificaremos de cambios importantes mediante:

- Aviso en la app
- Nueva solicitud de consentimiento si los cambios afectan tus derechos

Versión actual: 1.0.0
Fecha de última actualización: 1 de enero de 2026''',
            ),
            
            _buildSection(
              '10. Contacto',
              '''Si tienes preguntas sobre esta Política de Privacidad o sobre cómo manejamos tus datos:

📧 Email: letrixagame@gmail.com
🌐 Web: www.letrixagame.com (próximamente)

Desarrollador: Manuel López
Ubicación: Ponferrada, España''',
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