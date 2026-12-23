package dev.overdrivex.contract

import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import java.io.File
import kotlin.test.Test
import kotlin.test.assertEquals

class MessagesTest {
    private fun example(name: String) =
        File(System.getProperty("contract.examples"), "$name.json").readText()

    private fun <T> check(name: String, serializer: KSerializer<T>): T {
        val text = example(name)
        val value = ContractJson.decodeFromString(serializer, text)
        val written = ContractJson.encodeToString(serializer, value)
        assertEquals(value, ContractJson.decodeFromString(serializer, written))
        assertEquals(fields(text), fields(written))
        return value
    }

    private fun fields(text: String): JsonShape = shape(ContractJson.parseToJsonElement(text).jsonObject)

    private data class JsonShape(val fields: Map<String, JsonShape?>)

    private fun shape(json: JsonObject): JsonShape =
        JsonShape(json.mapValues { (_, value) -> (value as? JsonObject)?.let(::shape) })

    @Test
    fun `every example survives a round trip`() {
        check("info", Info.serializer())
        check("pair-request", PairRequest.serializer())
        check("pair-response", PairResponse.serializer())
        val status = check("status", Status.serializer())
        assertEquals(72, status.batteryPercent)
        assertEquals(-33.8568, status.location?.latitude)
    }

    @Test
    fun `a status with no readings matches the unknown example`() {
        assertEquals(
            Status(observedAt = "2026-12-24T01:30:00Z"),
            check("status-unknown", Status.serializer()),
        )
    }

    @Test
    fun `unknown fields and values are tolerated`() {
        val text = example("status")
            .replace("\"off\"", "\"hovering\"")
            .replaceFirst("{", "{\"newField\": 1,")
        assertEquals(Power.UNKNOWN, ContractJson.decodeFromString(Status.serializer(), text).power)
    }
}
