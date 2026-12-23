package dev.overdrivex.contract

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

const val CONTRACT_VERSION = 1

/** Reads and writes contract messages. Unknown fields and values are tolerated. */
val ContractJson = Json {
    ignoreUnknownKeys = true
    coerceInputValues = true
    encodeDefaults = true
}

@Serializable
enum class Power {
    @SerialName("on") ON,
    @SerialName("off") OFF,
    @SerialName("unknown") UNKNOWN,
}

@Serializable
enum class Recording {
    @SerialName("recording") RECORDING,
    @SerialName("idle") IDLE,
    @SerialName("unavailable") UNAVAILABLE,
}

@Serializable
data class Info(
    val contractVersion: Int,
    val carName: String,
    val simulated: Boolean,
)

@Serializable
data class PairRequest(val code: String, val deviceName: String)

@Serializable
data class PairResponse(val token: String, val carName: String)

@Serializable
data class Location(
    val latitude: Double,
    val longitude: Double,
    val accuracyMeters: Double?,
    val observedAt: String,
)

/** The car's latest readings. A null value means the car could not read it. */
@Serializable
data class Status(
    val observedAt: String,
    val power: Power = Power.UNKNOWN,
    val batteryPercent: Int? = null,
    val rangeKm: Int? = null,
    val charging: Boolean? = null,
    val auxBatteryVolts: Double? = null,
    val recording: Recording = Recording.UNAVAILABLE,
    val location: Location? = null,
)
