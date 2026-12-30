/* WindRP's select menu uses a temporary 800 x 22 BGRA surface. Keep the
   engine's centering, button images, input and all other text paths intact. */
#define CHOICE_CALL 0x43be87u
#define DRAW_STRING 0x427a40u
typedef int (__attribute__((thiscall)) *DrawStringFn)(void *, int, int, int *, int);

static int choice_mask(const wchar_t *text, uint8_t *dst, int stride, int width, int height) {
    enum { SS = 4, PAD = 32 };
    int result = 0, n = (int)wcslen(text);
    HDC dc = CreateCompatibleDC(NULL);
    if (!dc) return 0;
    BITMAPINFO info = {0};
    info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    info.bmiHeader.biWidth = (width + PAD*2)*SS;
    info.bmiHeader.biHeight = -(height + PAD*2)*SS;
    info.bmiHeader.biPlanes = 1;
    info.bmiHeader.biBitCount = 32;
    uint32_t *bits = NULL;
    HBITMAP bm = CreateDIBSection(dc, &info, DIB_RGB_COLORS, (void **)&bits, NULL, 0);
    if (!bm) { DeleteDC(dc); return 0; }
    HGDIOBJ oldbm = SelectObject(dc, bm);
    int pitch = info.bmiHeader.biWidth, rows = -info.bmiHeader.biHeight;
    SetTextColor(dc, RGB(255,255,255));
    SetBkMode(dc, TRANSPARENT);
    int size = (21*g_font_scale + 50)/100;
    // Draw one whole line at high resolution so that negative bearings,
    // descenders and the shadow are included in the final bounds.
    for (; size >= 8; --size) {
        HFONT font = CreateFontW(-size*SS,0,0,0,g_font_weight ? g_font_weight : FW_NORMAL,
            0,0,0,RUSSIAN_CHARSET,OUT_TT_PRECIS,0,ANTIALIASED_QUALITY,0,g_dialog_face);
        if (!font) break;
        HGDIOBJ oldfont = SelectObject(dc,font);
        if (g_enable_log) {
            wchar_t face[LF_FACESIZE]={0};
            GetTextFaceW(dc,LF_FACESIZE,face);
            log_msg("[choice] face=%ls",face);
        }
        SIZE extent;
        int ok = GetTextExtentPoint32W(dc,text,n,&extent) &&
                 extent.cx <= (width-10)*SS && extent.cy < rows-PAD*SS;
        if (ok) {
            memset(bits,0,pitch*rows*sizeof(*bits));
            ok = TextOutW(dc,PAD*SS,PAD*SS,text,n) && GdiFlush();
        }
        SelectObject(dc,oldfont);
        DeleteObject(font);
        if (!ok) continue;
        int left=pitch, right=-1, top=rows, bottom=-1;
        for (int y=0;y<rows;y++) for (int x=0;x<pitch;x++) {
            if (!(bits[y*pitch+x]&255)) continue;
            if (x<left) left=x;
            if (x>right) right=x;
            if (y<top) top=y;
            if (y>bottom) bottom=y;
        }
        if (right<left) break;
        int w=(right-left+SS)/SS, h=(bottom-top+SS)/SS;
        if (h+3>height || w+4>width || left+w*SS>pitch || top+h*SS>rows) continue;
        int y0=(height-h-1)/2;
        result=w+3;
        for (int y=0;y<height;y++) memset(dst+y*stride,0,result*4);
        for (int y=0;y<h;y++) for (int x=0;x<w;x++) {
            unsigned sum=0;
            for(int j=0;j<SS;j++) for(int k=0;k<SS;k++)
                sum+=bits[(top+y*SS+j)*pitch+left+x*SS+k]&255;
            unsigned a=(sum+SS*SS/2)/(SS*SS);
            if (!a) continue;
            uint32_t *px=(uint32_t*)(dst+(y+y0)*stride)+(x+1);
            uint32_t *shadow=(uint32_t*)(dst+(y+y0+1)*stride)+(x+2);
            *shadow=(a*210/255)<<24;
            // Straight alpha over the previously drawn black shadow.
            unsigned alpha=a+((*px>>24)*(255-a)+127)/255;
            unsigned gb=(200*a+alpha/2)/alpha;
            *px=(alpha<<24)|(((255*a+alpha/2)/alpha)<<16)|(gb<<8)|gb;
        }
        log_msg("[choice] size=%d ink=%dx%d width=%d",size,w,h,result);
        break;
    }
    SelectObject(dc,oldbm);
    DeleteObject(bm);
    DeleteDC(dc);
    return result;
}

static int __attribute__((thiscall)) draw_choice(uint8_t *renderer,int a,int b,int *out,int d) {
    uint8_t *surface=*(uint8_t**)(renderer+0x20);
    const char *sjis=*(const char**)(renderer+0x14);
    wchar_t text[512];
    if (surface && sjis && out && surface[0x42] &&
        *(int*)(surface+0x44)==800 && *(int*)(surface+0x48)==22 &&
        *(int*)(surface+0x4c)==32 && *(int*)(surface+0x50)==4 &&
        MultiByteToWideChar(932,MB_ERR_INVALID_CHARS,sjis,-1,text,512)) {
        for(wchar_t *p=text;*p;p++) {
            if (*p==0x2015) *p=0x2014;
            if (*p==0x226a) *p=0xab;
            if (*p==0x226b) *p=0xbb;
        }
        int stride=*(int*)(surface+0x54);
        uint8_t *dst=*(uint8_t**)(surface+0x64);
        if (dst && (stride==3200 || stride==-3200)) {
            int width=choice_mask(text,dst,stride,800,22);
            if (width) { *out=width; return 1; }
        }
    }
    log_msg("[choice] fallback to engine");
    return ((DrawStringFn)DRAW_STRING)(renderer,a,b,out,d);
}

static void install_choice_text(void) {
    uint8_t call[5]={0xe8};
    uint32_t rel=DRAW_STRING-(CHOICE_CALL+5);
    memcpy(call+1,&rel,4);
    if (memcmp((void*)CHOICE_CALL,call,sizeof(call))) return;
    rel=(uintptr_t)draw_choice-(CHOICE_CALL+5);
    memcpy(call+1,&rel,4);
    if (patch_bytes(CHOICE_CALL,call,sizeof(call))) log_msg("[choice] installed");
}


