pragma Singleton
import Quickshell

// Vérification et conversion des adresses IP
Singleton {
    function isV4(text) {
        const p = text.split(".")
        return p.length === 4 && p.every(n => /^\d{1,3}$/.test(n) && Number(n) < 256)
    }

    function isV6(text) {
        if (!/^[0-9a-fA-F:.]+$/.test(text) || text.includes(":::"))
            return false
        const halves = text.split("::")
        if (halves.length > 2)
            return false
        let groups = 0
        for (const half of halves) {
            if (half === "")
                continue
            const parts = half.split(":")
            for (let i = 0; i < parts.length; i++) {
                const last = half === halves[halves.length - 1] && i === parts.length - 1
                if (last && isV4(parts[i]))
                    groups += 2
                else if (/^[0-9a-fA-F]{1,4}$/.test(parts[i]))
                    groups++
                else
                    return false
            }
        }
        return halves.length === 2 ? groups < 8 : groups === 8
    }

    // Nombre IPv4 sur 32 bits
    function number(ip) {
        return ip.split(".").reduce((n, part) => n * 256 + Number(part), 0)
    }

    // « 255.255.255.0 », « /24 » ou « 24 » → 24 ; -1 si invalide
    function prefix(text, max) {
        const t = text.trim().replace(/^\//, "")
        if (/^\d{1,3}$/.test(t))
            return Number(t) >= 1 && Number(t) <= max ? Number(t) : -1
        if (max !== 32 || !isV4(t))
            return -1
        const bits = number(t).toString(2).padStart(32, "0")
        return /^1+0*$/.test(bits) ? bits.lastIndexOf("1") + 1 : -1
    }

    // La passerelle est-elle joignable depuis cette adresse ?
    function sameNetwork(a, b, bits) {
        const size = Math.pow(2, 32 - bits)
        return Math.floor(number(a) / size) === Math.floor(number(b) / size)
    }

    // « 1.1.1.1 9.9.9.9 » ou « 1.1.1.1, 9.9.9.9 » → liste
    function list(text) {
        return text.split(/[\s,;]+/).filter(t => t !== "")
    }
}
