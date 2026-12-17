package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import java.math.BigDecimal

class ScenarioParseException(
    message: String,
    cause: Throwable? = null,
) : IllegalArgumentException(message, cause)

/**
 * Chuyển Scenario JSON v1 thành ProposalV1.
 *
 * Parser chỉ xác thực cú pháp, cấu trúc, trường đóng, kiểu và chuyển số.
 * Quan hệ ID/alias, thứ tự tham chiếu, parent, token tồn tại và mô phỏng
 * tài liệu thuộc Validator MC-1b.3.
 */
object ScenarioParser {
    private const val SCHEMA = "ceiling-canvas.scenario"
    private const val VERSION = 1
    private const val MAX_OPERATIONS = 100
    private const val MAX_TEXT_CODE_POINTS = 2_000

    fun parse(input: String): ProposalV1 {
        val root = try {
            StrictJson.parse(input, StrictJson.MAX_SCENARIO_BYTES)
        } catch (e: Exception) {
            throw ScenarioParseException("Scenario JSON không hợp lệ: ${e.message}", e)
        }

        return try {
            parseRoot(root)
        } catch (e: ScenarioParseException) {
            throw e
        } catch (e: Exception) {
            throw ScenarioParseException("Scenario không hợp lệ: ${e.message}", e)
        }
    }

    private fun parseRoot(value: StrictJsonValue): ProposalV1 {
        val root = objectValue(
            value,
            "$",
            required = setOf("schema", "version", "base", "operations"),
        )

        val schema = string(required(root, "schema", "$"), "$.schema")
        if (schema != SCHEMA) fail("$.schema phải là $SCHEMA")

        val version = integer(required(root, "version", "$"), "$.version")
        if (version != VERSION) fail("$.version không hỗ trợ: $version")

        val baseObject = objectValue(
            required(root, "base", "$"),
            "$.base",
            required = setOf("contextId", "documentFingerprint"),
        )
        val base = ProposalBase(
            contextId = nonBlankString(
                required(baseObject, "contextId", "$.base"),
                "$.base.contextId",
            ),
            documentFingerprint = nonBlankString(
                required(baseObject, "documentFingerprint", "$.base"),
                "$.base.documentFingerprint",
            ),
        )

        val operationValues = arrayValue(
            required(root, "operations", "$"),
            "$.operations",
        )
        if (operationValues.isEmpty() || operationValues.size > MAX_OPERATIONS) {
            fail("$.operations phải có 1..$MAX_OPERATIONS phần tử")
        }

        val operations = operationValues.mapIndexed { index, item ->
            parseOperation(item, "$.operations[$index]")
        }
        return ProposalV1(base, operations)
    }

    private fun parseOperation(value: StrictJsonValue, path: String): ProposalOperation {
        val raw = rawObject(value, path)
        val op = string(required(raw, "name", path), "$path.name")
        val members = objectValue(
            value,
            path,
            required = setOf("name", "arguments"),
        )
        val argsValue = required(members, "arguments", path)
        val argsPath = "$path.arguments"

        return when (op) {
            "create" -> parseCreate(argsValue, argsPath)
            "move" -> {
                val args = objectValue(
                    argsValue,
                    argsPath,
                    required = setOf("target", "x", "y"),
                )
                MoveOperation(
                    target = nodeRef(required(args, "target", argsPath), "$argsPath.target"),
                    x = floatNumber(required(args, "x", argsPath), "$argsPath.x"),
                    y = floatNumber(required(args, "y", argsPath), "$argsPath.y"),
                )
            }
            "resize" -> {
                val args = objectValue(
                    argsValue,
                    argsPath,
                    required = setOf("target", "width", "height"),
                )
                ResizeOperation(
                    target = nodeRef(required(args, "target", argsPath), "$argsPath.target"),
                    width = floatNumber(required(args, "width", argsPath), "$argsPath.width"),
                    height = floatNumber(required(args, "height", argsPath), "$argsPath.height"),
                )
            }
            "paint" -> {
                val args = objectValue(
                    argsValue,
                    argsPath,
                    required = setOf("target", "paint"),
                )
                PaintOperation(
                    target = nodeRef(required(args, "target", argsPath), "$argsPath.target"),
                    paint = paint(required(args, "paint", argsPath), "$argsPath.paint"),
                )
            }
            "delete" -> {
                val args = objectValue(
                    argsValue,
                    argsPath,
                    required = setOf("target"),
                )
                DeleteOperation(
                    target = nodeRef(required(args, "target", argsPath), "$argsPath.target"),
                )
            }
            else -> fail("$path.name không hỗ trợ thao tác: $op")
        }
    }

    private fun parseCreate(value: StrictJsonValue, path: String): CreateOperation {
        val raw = rawObject(value, path)
        val type = string(required(raw, "type", path), "$path.type")

        val common = setOf("alias", "type", "name", "parent", "bounds")
        val requiredKeys = when (type) {
            "frame" -> common + "fill"
            "rect" -> common + setOf("fill", "cornerRadius")
            "text" -> common + setOf("text", "color", "fontSize")
            else -> fail("$path.type không hỗ trợ: $type")
        }
        val args = objectValue(
            value,
            path,
            required = requiredKeys,
            optional = setOf("index"),
        )

        val alias = string(required(args, "alias", path), "$path.alias")
        val name = string(required(args, "name", path), "$path.name")
        val bounds = bounds(required(args, "bounds", path), "$path.bounds")
        val parentValue = required(args, "parent", path)
        val parent = if (parentValue === StrictJsonValue.NullValue) {
            null
        } else {
            nodeRef(parentValue, "$path.parent")
        }
        val index = args["index"]?.let { integer(it, "$path.index") }
        if (index != null && index < 0) fail("$path.index không được âm")

        val node = when (type) {
            "frame" -> ProposedFrame(
                name = name,
                bounds = bounds,
                fill = paint(required(args, "fill", path), "$path.fill"),
            )
            "rect" -> ProposedRect(
                name = name,
                bounds = bounds,
                fill = paint(required(args, "fill", path), "$path.fill"),
                cornerRadius = dim(
                    required(args, "cornerRadius", path),
                    "$path.cornerRadius",
                ),
            )
            "text" -> {
                val text = string(required(args, "text", path), "$path.text")
                val codePoints = text.codePointCount(0, text.length)
                if (codePoints > MAX_TEXT_CODE_POINTS) {
                    fail("$path.text vượt $MAX_TEXT_CODE_POINTS Unicode code points")
                }
                val colorValue = paint(
                    required(args, "color", path),
                    "$path.color",
                ) ?: fail("$path.color không được null")
                ProposedText(
                    name = name,
                    bounds = bounds,
                    text = text,
                    color = colorValue,
                    fontSize = dim(
                        required(args, "fontSize", path),
                        "$path.fontSize",
                    ),
                )
            }
            else -> error("Unreachable create type")
        }

        return CreateOperation(alias, node, parent, index)
    }

    private fun bounds(value: StrictJsonValue, path: String): Rect {
        val obj = objectValue(
            value,
            path,
            required = setOf("x", "y", "width", "height"),
        )
        return Rect(
            x = floatNumber(required(obj, "x", path), "$path.x"),
            y = floatNumber(required(obj, "y", path), "$path.y"),
            width = floatNumber(required(obj, "width", path), "$path.width"),
            height = floatNumber(required(obj, "height", path), "$path.height"),
        )
    }

    private fun nodeRef(value: StrictJsonValue, path: String): NodeRef {
        val obj = rawObject(value, path)
        return when (obj.keys) {
            setOf("id") -> NodeRef.ExistingId(
                NodeId(string(required(obj, "id", path), "$path.id")),
            )
            setOf("alias") -> NodeRef.ScenarioAlias(
                string(required(obj, "alias", path), "$path.alias"),
            )
            else -> fail("$path phải có đúng một trường id hoặc alias")
        }
    }

    private fun paint(value: StrictJsonValue, path: String): Paint? {
        if (value === StrictJsonValue.NullValue) return null
        val obj = rawObject(value, path)
        return when (obj.keys) {
            setOf("solid") -> {
                val hex = string(required(obj, "solid", path), "$path.solid")
                Paint.Solid(ColorArgb.fromHex(hex))
            }
            setOf("token") -> {
                val token = string(required(obj, "token", path), "$path.token")
                Paint.TokenRef(token)
            }
            else -> fail("$path phải có đúng một trường solid hoặc token")
        }
    }

    private fun dim(value: StrictJsonValue, path: String): Dim {
        val obj = rawObject(value, path)
        return when (obj.keys) {
            setOf("dp") -> Dim.Fixed(
                floatNumber(required(obj, "dp", path), "$path.dp"),
            )
            setOf("token") -> Dim.Ref(
                string(required(obj, "token", path), "$path.token"),
            )
            else -> fail("$path phải có đúng một trường dp hoặc token")
        }
    }

    private fun floatNumber(value: StrictJsonValue, path: String): Float {
        val lexeme = (value as? StrictJsonValue.NumberValue)?.lexeme
            ?: fail("$path phải là số JSON")
        val decimal = try {
            BigDecimal(lexeme)
        } catch (e: NumberFormatException) {
            fail("$path có lexeme số không hợp lệ")
        }
        val result = lexeme.toFloatOrNull()
            ?: fail("$path không chuyển được sang Float")
        if (!result.isFinite()) fail("$path vượt miền Float hữu hạn")
        if (decimal.compareTo(BigDecimal.ZERO) != 0 && result == 0f) {
            fail("$path bị underflow khi chuyển sang Float")
        }
        return result
    }

    private fun integer(value: StrictJsonValue, path: String): Int {
        val lexeme = (value as? StrictJsonValue.NumberValue)?.lexeme
            ?: fail("$path phải là số nguyên")
        return try {
            BigDecimal(lexeme).intValueExact()
        } catch (e: ArithmeticException) {
            fail("$path phải là số nguyên trong miền Int")
        } catch (e: NumberFormatException) {
            fail("$path có lexeme số không hợp lệ")
        }
    }

    private fun nonBlankString(value: StrictJsonValue, path: String): String {
        val result = string(value, path)
        if (result.isBlank()) fail("$path không được rỗng")
        return result
    }

    private fun string(value: StrictJsonValue, path: String): String =
        (value as? StrictJsonValue.StringValue)?.value
            ?: fail("$path phải là chuỗi")

    private fun arrayValue(value: StrictJsonValue, path: String): List<StrictJsonValue> =
        (value as? StrictJsonValue.ArrayValue)?.elements
            ?: fail("$path phải là mảng")

    private fun rawObject(value: StrictJsonValue, path: String): Map<String, StrictJsonValue> =
        (value as? StrictJsonValue.ObjectValue)?.members
            ?: fail("$path phải là object")

    private fun objectValue(
        value: StrictJsonValue,
        path: String,
        required: Set<String>,
        optional: Set<String> = emptySet(),
    ): Map<String, StrictJsonValue> {
        val members = rawObject(value, path)
        val missing = required - members.keys
        val unknown = members.keys - required - optional
        if (missing.isNotEmpty()) {
            fail("$path thiếu trường: ${missing.sorted().joinToString()}")
        }
        if (unknown.isNotEmpty()) {
            fail("$path có trường lạ: ${unknown.sorted().joinToString()}")
        }
        return members
    }

    private fun required(
        members: Map<String, StrictJsonValue>,
        key: String,
        path: String,
    ): StrictJsonValue = members[key] ?: fail("$path thiếu trường $key")

    private fun fail(message: String): Nothing =
        throw ScenarioParseException(message)
}
