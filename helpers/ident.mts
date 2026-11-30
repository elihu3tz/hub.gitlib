// ident.mts — the owner's rule, and a file scan
// node --experimental-strip-types ident.mts FILE..
import { readFileSync } from "node:fs";
type TFU = "T" | "F" | "U";
export function check(ident: number,
        encoding: string): TFU {
        if (ident === 2) return "F";
        if (ident === 4)
                return encoding === "utf-8"
                        ? "F" : "T";
        if (ident === 8) return "T";
        return "U";
}
const gcd = (a: number, b: number): number =>
        b ? gcd(b, a % b) : a;
for (const f of process.argv.slice(2)) {
        const s = readFileSync(f, "utf8");
        const ws = s.split("\n")
                .map(l => /^ */.exec(l)![0].length)
                .filter(n => n > 0);
        const tab = /^\t/m.test(s);
        const unit = tab ? 8
                : ws.length ? ws.reduce(gcd) : 0;
        const wide = s.split("\n")
                .filter(l => l.length > 60).length;
        console.log(JSON.stringify({ file: f,
                unit, ident: check(unit, "u8"),
                over60: wide }));
}
