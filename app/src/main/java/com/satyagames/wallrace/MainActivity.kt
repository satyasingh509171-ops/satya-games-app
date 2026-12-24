package com.satyagames.wallrace

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlin.random.Random

private val Night = Color(0xFF081426)
private val Cyan = Color(0xFF37E6FF)
private val Pink = Color(0xFFFF477E)
private data class Obstacle(val lane: Int, var y: Float, val coin: Boolean)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { WallRaceApp() }
    }
}

@Composable
private fun WallRaceApp() {
    var started by remember { mutableStateOf(false) }
    var ended by remember { mutableStateOf(false) }
    var mode by remember { mutableStateOf("ENDLESS") }
    var lane by remember { mutableIntStateOf(1) }
    var score by remember { mutableIntStateOf(0) }
    var lives by remember { mutableIntStateOf(3) }
    var level by remember { mutableIntStateOf(1) }
    var tick by remember { mutableIntStateOf(0) }
    val obstacles = remember { mutableStateListOf<Obstacle>() }
    var jumpTicks by remember { mutableIntStateOf(0) }

    fun startGame(selectedMode: String) {
        mode = selectedMode
        lane = 1
        score = 0
        lives = 3
        level = 1
        tick = 0
        jumpTicks = 0
        obstacles.clear()
        ended = false
        started = true
    }

    LaunchedEffect(started, ended) {
        while (started && !ended) {
            delay(32)
            tick++
            if (tick % 42 == 0 && obstacles.size < 8) {
                obstacles.add(Obstacle(Random.nextInt(3), -30f, Random.nextFloat() < 0.28f))
            }
            val speed = (5f + level * 0.35f).coerceAtMost(12f)
            val iterator = obstacles.listIterator()
            while (iterator.hasNext()) {
                val item = iterator.next()
                item.y += speed
                if (item.y in 420f..490f && item.lane == lane) {
                    if (item.coin) {
                        score += 10
                        iterator.remove()
                    } else if (jumpTicks == 0) {
                        lives--
                        iterator.remove()
                        if (lives <= 0) ended = true
                    } else {
                        iterator.remove()
                    }
                } else if (item.y > 650f) {
                    iterator.remove()
                }
            }
            if (jumpTicks > 0) jumpTicks--
            level = if (mode == "LEVELS") (score / 100 + 1).coerceAtMost(10)
                    else (score / 150 + 1).coerceAtMost(20)
        }
    }

    MaterialTheme(colorScheme = darkColorScheme(
        primary = Cyan, background = Night, surface = Color(0xFF10243D)
    )) {
        Column(
            modifier = Modifier.fillMaxSize().background(Night).padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text("SATYA GAMES", color = Cyan, fontSize = 14.sp, fontWeight = FontWeight.Bold)
            Text("NEON RUSH COIN", color = Color.White, fontSize = 28.sp, fontWeight = FontWeight.Black)
            Image(
                painter = painterResource(R.drawable.neon_rush_coin_logo),
                contentDescription = "NEON RUSH COIN game logo",
                modifier = Modifier.size(112.dp),
                contentScale = ContentScale.Fit
            )
            Spacer(Modifier.height(10.dp))
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Stat("SCORE", score.toString())
                Stat("LEVEL", level.toString())
                Stat("LIVES", "♥ $lives")
            }
            Spacer(Modifier.height(12.dp))
            Canvas(
                modifier = Modifier.weight(1f).fillMaxWidth()
                    .pointerInput(started, ended) {
                        detectDragGestures { change, drag ->
                            change.consume()
                            if (started && !ended && kotlin.math.abs(drag.x) > 12f) {
                                lane = (lane + if (drag.x > 0) 1 else -1).coerceIn(0, 2)
                            }
                        }
                    }
            ) {
                val laneWidth = size.width / 3f
                // Draw each lane divider in one call instead of dozens of per-frame segments.
                val laneDash = PathEffect.dashPathEffect(floatArrayOf(22f, 20f))
                for (i in 1..2) {
                    drawLine(
                        color = Color(0xFF244765),
                        start = Offset(laneWidth * i, 0f),
                        end = Offset(laneWidth * i, size.height),
                        strokeWidth = 3f,
                        pathEffect = laneDash
                    )
                }
                obstacles.forEach { item ->
                    val center = Offset(laneWidth * (item.lane + 0.5f), item.y)
                    if (item.coin) {
                        drawCircle(Color(0xFFFFD84D), 13f, center)
                    } else {
                        drawRoundRect(Pink,
                            Offset(center.x - 29f, center.y - 22f),
                            androidx.compose.ui.geometry.Size(58f, 44f),
                            cornerRadius = androidx.compose.ui.geometry.CornerRadius(8f))
                    }
                }
                val playerY = size.height * 0.82f - if (jumpTicks > 0) 85f else 0f
                val playerCenter = Offset(laneWidth * (lane + 0.5f), playerY)
                drawRoundRect(Cyan, Offset(playerCenter.x - 20f, playerCenter.y - 27f),
                    androidx.compose.ui.geometry.Size(40f, 54f),
                    cornerRadius = androidx.compose.ui.geometry.CornerRadius(10f))
                drawCircle(Color.White, 4f, Offset(playerCenter.x - 7f, playerCenter.y - 12f))
                drawCircle(Color.White, 4f, Offset(playerCenter.x + 7f, playerCenter.y - 12f))
            }
            Spacer(Modifier.height(12.dp))
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = { lane = (lane - 1).coerceAtLeast(0) },
                    modifier = Modifier.weight(1f), enabled = started && !ended) { Text("← LEFT") }
                Button(onClick = { if (started && !ended) jumpTicks = 12 },
                    modifier = Modifier.weight(1f), enabled = started && !ended) { Text("JUMP") }
                Button(onClick = { lane = (lane + 1).coerceAtMost(2) },
                    modifier = Modifier.weight(1f), enabled = started && !ended) { Text("RIGHT →") }
            }
            Spacer(Modifier.height(10.dp))
            if (!started || ended) {
                Text(if (ended) "GAME OVER  •  Score: $score" else "Dodge walls and collect coins!",
                    color = Color.White, fontWeight = FontWeight.SemiBold)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = { startGame("ENDLESS") }) { Text("ENDLESS") }
                    Button(onClick = { startGame("LEVELS") }) { Text("LEVELS") }
                }
            } else {
                Text("$mode MODE  •  Swipe or use buttons", color = Color.LightGray, fontSize = 12.sp)
                TextButton(onClick = { ended = true }) { Text("PAUSE / END GAME") }
            }
        }
    }
}

@Composable
private fun Stat(label: String, value: String) {
    Surface(color = Color(0xFF10243D), shape = RoundedCornerShape(12.dp)) {
        Column(Modifier.padding(horizontal = 18.dp, vertical = 9.dp),
            horizontalAlignment = Alignment.CenterHorizontally) {
            Text(label, color = Color.LightGray, fontSize = 10.sp)
            Text(value, color = Cyan, fontWeight = FontWeight.Bold)
        }
    }
}
