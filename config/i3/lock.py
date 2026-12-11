#!/usr/bin/env python3
"""Tela de bloqueio: print desfocado + foto em círculo + campo de senha com bolinhas (PAM)."""
import os, subprocess, getpass, ctypes, time, tkinter as tk
from ctypes import c_int, c_void_p, c_char_p, POINTER, Structure, CFUNCTYPE, cast, sizeof
from PIL import Image, ImageDraw, ImageFilter, ImageTk, ImageFont

IMG = os.path.expanduser("~/.config/i3/lock-photo.jpg")
SHOT = "/tmp/lock-shot.png"
USER = getpass.getuser()
GOLD = "#c9a24b"; CREAM = "#f4efe3"; JADE = "#6f8f82"; RED = "#c4685c"

class PamMessage(Structure): _fields_ = [("msg_style", c_int), ("msg", c_char_p)]
class PamResponse(Structure): _fields_ = [("resp", c_void_p), ("resp_retcode", c_int)]
CONV = CFUNCTYPE(c_int, c_int, POINTER(POINTER(PamMessage)), POINTER(POINTER(PamResponse)), c_void_p)
class PamConv(Structure): _fields_ = [("conv", CONV), ("appdata_ptr", c_void_p)]
libpam = ctypes.CDLL("libpam.so.0"); libc = ctypes.CDLL("libc.so.6")
libc.calloc.restype = c_void_p; libc.calloc.argtypes = [ctypes.c_size_t, ctypes.c_size_t]
libc.strdup.restype = c_void_p; libc.strdup.argtypes = [c_char_p]
libpam.pam_start.argtypes = [c_char_p, c_char_p, POINTER(PamConv), POINTER(c_void_p)]
libpam.pam_authenticate.argtypes = [c_void_p, c_int]
libpam.pam_end.argtypes = [c_void_p, c_int]

def check(pw):
    pwb = pw.encode()
    def conv(n, msg, resp, _):
        arr = libc.calloc(n, sizeof(PamResponse))
        for i in range(n):
            if msg[i].contents.msg_style == 1:
                r = cast(arr + i * sizeof(PamResponse), POINTER(PamResponse))
                r.contents.resp = libc.strdup(pwb)
        resp[0] = cast(arr, POINTER(PamResponse))
        return 0
    cb = CONV(conv)
    handle = c_void_p()
    pc = PamConv(cb, None)
    if libpam.pam_start(b"login", USER.encode(), ctypes.byref(pc), ctypes.byref(handle)) != 0:
        return False
    ok = libpam.pam_authenticate(handle, 0) == 0
    libpam.pam_end(handle, 0)
    return ok

subprocess.run(["import", "-window", "root", SHOT])
try: os.chmod(SHOT, 0o600)
except OSError: pass

root = tk.Tk(); root.withdraw()
W, H = root.winfo_screenwidth(), root.winfo_screenheight()
cx = W // 2

bg = Image.open(SHOT).convert("RGBA").resize((W, H)).filter(ImageFilter.GaussianBlur(10))
bg = Image.alpha_composite(bg, Image.new("RGBA", (W, H), (0, 0, 0, 175)))

D = 170; acy = H // 2 - 90
if os.path.exists(IMG):
    ph = Image.open(IMG).convert("RGB"); s = min(ph.size)
    l, t = (ph.width - s) // 2, (ph.height - s) // 2
    ph = ph.crop((l, t, l + s, t + s)).resize((D, D), Image.LANCZOS)
else:
    ph = Image.new("RGB", (D, D), (61, 90, 79))
    try:
        f = ImageFont.truetype("/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Regular.ttf", 80)
        ImageDraw.Draw(ph).text((D // 2, D // 2), USER[:1].upper(), font=f, fill=(244, 239, 227), anchor="mm")
    except Exception:
        pass
mask = Image.new("L", (D, D), 0); ImageDraw.Draw(mask).ellipse((0, 0, D - 1, D - 1), fill=255)
ring = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ImageDraw.Draw(ring).ellipse((cx - D//2 - 6, acy - D//2 - 6, cx + D//2 + 6, acy + D//2 + 6),
                             outline=(201, 162, 75, 255), width=4)
bg = Image.alpha_composite(bg, ring)
bg.paste(ph, (cx - D // 2, acy - D // 2), mask)

BW, BH = 340, 52
bx1, by1 = cx - BW // 2, H // 2 + 60
box = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ImageDraw.Draw(box).rounded_rectangle((bx1, by1, bx1 + BW, by1 + BH), radius=26,
    fill=(27, 42, 38, 190), outline=(201, 162, 75, 255), width=2)
bg = Image.alpha_composite(bg, box)

root.overrideredirect(True)
root.geometry(f"{W}x{H}+0+0")
root.config(cursor="none")
cv = tk.Canvas(root, width=W, height=H, highlightthickness=0, bd=0)
cv.pack()
photo = ImageTk.PhotoImage(bg.convert("RGB"))
cv.create_image(0, 0, anchor="nw", image=photo)

F = "JetBrains Mono"
clock = cv.create_text(cx, int(H * 0.13), text="", fill=CREAM, font=(F, 72, "bold"))
date = cv.create_text(cx, int(H * 0.13) + 62, text="", fill=GOLD, font=(F, 16))
cv.create_text(cx, H // 2 + 22, text=USER, fill=CREAM, font=(F, 16))
dots = cv.create_text(cx, by1 + BH // 2, text="", fill=CREAM, font=(F, 18))
hint = cv.create_text(cx, by1 + BH // 2, text="digite a senha", fill=JADE, font=(F, 12))
msg = cv.create_text(cx, by1 + BH + 28, text="", fill=RED, font=(F, 12))

pw = []
def tick():
    cv.itemconfig(clock, text=time.strftime("%H:%M"))
    cv.itemconfig(date, text=time.strftime("%A, %d/%m"))
    root.after(10000, tick)

def refresh():
    cv.itemconfig(dots, text="●" * len(pw))
    cv.itemconfig(hint, text="" if pw else "digite a senha")

def key(e):
    if e.keysym == "Return":
        if not pw: return
        cv.itemconfig(msg, text="verificando...", fill=JADE); root.update()
        if check("".join(pw)):
            root.destroy(); return
        pw.clear(); refresh()
        cv.itemconfig(msg, text="senha incorreta", fill=RED)
    elif e.keysym == "BackSpace":
        if pw: pw.pop()
        refresh()
    elif e.keysym == "Escape":
        pw.clear(); refresh(); cv.itemconfig(msg, text="")
    elif len(e.char) == 1 and ord(e.char) >= 32:
        pw.append(e.char); cv.itemconfig(msg, text=""); refresh()

root.bind("<Key>", key)
tick()
root.deiconify(); root.update()
root.focus_force()
for _ in range(50):
    try:
        root.grab_set_global(); break
    except tk.TclError:
        time.sleep(0.1)
root.mainloop()
try: os.remove(SHOT)
except OSError: pass
