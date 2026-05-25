package milang.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch
import milang.model.RunResult
import milang.service.LangService
import java.io.File
import javax.swing.JFileChooser
import javax.swing.filechooser.FileNameExtensionFilter

@Composable
fun MainWindow() {
    val service = remember { LangService() }
    val scope   = rememberCoroutineScope()

    var filePath by remember { mutableStateOf("") }
    var result   by remember { mutableStateOf<RunResult?>(null) }
    var running  by remember { mutableStateOf(false) }

    // Colores del tema oscuro
    val green   = Color(0xFF2E7D32)
    val red     = Color(0xFFC62828)
    val yellow  = Color(0xFFF57F17)
    val bg      = Color(0xFF1E1E1E)
    val surface = Color(0xFF2D2D2D)
    val text    = Color(0xFFEEEEEE)

    Column(
        modifier = Modifier.fillMaxSize().background(bg).padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // CAMBIO: Título actualizado con el nombre de tu lenguaje
        Text("VeriLang — Runner Workbench", color = text, fontSize = 22.sp)

        // Fila superior: campo de ruta, botón de seleccionar archivo, botón de correr
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = filePath,
                onValueChange = { filePath = it },
                // CAMBIO: Etiqueta explícita con tu extensión .vl
                label = { Text("Ruta del archivo fuente (.vl)", color = Color.Gray) },
                modifier = Modifier.weight(1f),
                singleLine = true,
                colors = OutlinedTextFieldDefaults.colors(
                    focusedTextColor = text, unfocusedTextColor = text,
                    focusedBorderColor = Color(0xFF90CAF9), unfocusedBorderColor = Color.Gray
                ),
                textStyle = LocalTextStyle.current.copy(fontFamily = FontFamily.Monospace)
            )

            Button(
                onClick = {
                    val chooser = JFileChooser().apply {
                        // CAMBIO: Filtro configurado estrictamente para reconocer archivos .vl
                        fileFilter = FileNameExtensionFilter("Archivos de VeriLang (*.vl)", "vl")
                        currentDirectory = File(System.getProperty("user.home"))
                    }
                    if (chooser.showOpenDialog(null) == JFileChooser.APPROVE_OPTION)
                        filePath = chooser.selectedFile.absolutePath
                },
                colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF455A64))
            ) {
                Text("Buscar")
            }

            Button(
                onClick = {
                    scope.launch {
                        running = true
                        result  = service.run(filePath.trim())
                        running = false
                    }
                },
                enabled = filePath.isNotBlank() && !running,
                colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF1565C0))
            ) {
                if (running)
                    CircularProgressIndicator(modifier = Modifier.size(18.dp), color = text, strokeWidth = 2.dp)
                else
                    Text("Correr")
            }
        }

        // Panel de resultados, aparece solo después de ejecutar
        result?.let { r ->
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(surface, RoundedCornerShape(8.dp))
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                // Estado del Parser (OK/FAIL) y verificaciones semánticas en pantalla
                Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                    StatusChip("Parse",      r.parseOk,      green, red)
                    StatusChip("Types",      r.typeCheckOk, green, yellow)
                    StatusChip("Semántica", r.semanticOk,  green, red)
                    if (r.module.isNotBlank())
                        Text("módulo: ${r.module}", color = Color(0xFF90CAF9), fontFamily = FontFamily.Monospace)
                }

                // Resumen del AST (Aquí se pintará la lista de módulos extraídos por tu RunnerJson.rsc)
                if (r.resumen.isNotBlank()) {
                    Text(r.resumen, color = Color(0xFF9E9E9E), fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                }

                // Error general del parser o ejecución
                if (r.error.isNotBlank()) {
                    SectionBox("Error", r.error, red)
                }

                // Errores de tipos
                if (r.typeErrors.isNotEmpty()) {
                    SectionBox("Errores de tipos", r.typeErrors.joinToString("\n"), yellow)
                }

                // Errores semánticos
                if (r.semanticErrors.isNotEmpty()) {
                    SectionBox("Errores semánticos", r.semanticErrors.joinToString("\n"), yellow)
                }

                // Código formateado
                if (r.codigoFormateado.isNotBlank()) {
                    SectionBox("Código fuente analizado", r.codigoFormateado, Color(0xFF90CAF9))
                }

                // Salida del programa generada por el intérprete
                if (r.output.isNotEmpty()) {
                    SectionBox("Output de ejecución", r.output.joinToString("\n"), green)
                }
            }
        }
    }
}

// Chip de estado coloreado (OK / FAIL)
@Composable
private fun StatusChip(label: String, ok: Boolean, okColor: Color, failColor: Color) {
    val color = if (ok) okColor else failColor
    Box(
        modifier = Modifier
            .background(color.copy(alpha = 0.2f), RoundedCornerShape(4.dp))
            .padding(horizontal = 10.dp, vertical = 4.dp)
    ) {
        Text("$label: ${if (ok) "OK" else "FAIL"}", color = color, fontSize = 12.sp)
    }
}

// Caja con título y contenido scrolleable
@Composable
private fun SectionBox(title: String, content: String, color: Color) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(title, color = color, fontSize = 13.sp)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(color.copy(alpha = 0.07f), RoundedCornerShape(4.dp))
                .padding(10.dp)
                .heightIn(max = 200.dp)
                .verticalScroll(rememberScrollState())
        ) {
            Text(content, color = Color(0xFFEEEEEE), fontFamily = FontFamily.Monospace, fontSize = 13.sp)
        }
    }
}