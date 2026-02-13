window.addEventListener('message', function(event) {
    var item = event.data;
    if (item.type === "ui") {
        const container = document.getElementById("container");
        if (item.status) {
            container.style.display = "flex";
            // Panel açıldığında her zaman ilk sekmeyi aktif et (Opsiyonel)
            resetToDefaultTab();
        } else {
            container.style.display = "none";
        }
    }
});

// Sekme Değiştirme Fonksiyonu
function showTab(tabName, btn) {
    const tabs = document.querySelectorAll('.tab-content');
    const btns = document.querySelectorAll('.nav-btn');
    
    // Tüm sekmeleri gizle ve butonların aktifliğini kaldır
    tabs.forEach(t => {
        t.style.display = 'none';
        t.classList.remove('active');
    });
    btns.forEach(b => b.classList.remove('active'));
    
    // Seçilen sekmeyi göster ve butonu aktif yap
    const targetTab = document.getElementById(tabName + '-section');
    if (targetTab) {
        targetTab.style.display = 'flex';
        targetTab.classList.add('active'); // CSS animasyonunu tetikler
        btn.classList.add('active');
    }
}

// Panel her açıldığında varsayılan sekmeye dönmek için
function resetToDefaultTab() {
    const defaultBtn = document.querySelector('.nav-btn');
    if (defaultBtn) {
        showTab('create', defaultBtn);
    }
}

// Global Wipe İşlemi
document.getElementById("wipe-btn").addEventListener("click", function() {
    const itemName = document.getElementById("item-name").value;
    
    if (itemName.trim() !== "") {
        // NUI Geri Bildirimi (Butonu geçici olarak devre dışı bırakma gibi eklenebilir)
        fetch(`https://${GetParentResourceName()}/deleteItem`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({ itemName: itemName })
        });
        
        // Inputu temizle
        document.getElementById("item-name").value = "";
    } else {
        // Buraya basit bir bildirim sistemi eklenebilir
        console.log("Item ismi boş olamaz.");
    }
});

// Panel Kapatma (Buton ile)
document.getElementById("close-btn").addEventListener("click", function() {
    closeUI();
});

// ESC Tuşu ile Kapatma
document.onkeyup = function (data) {
    if (data.which == 27) { // 27 = ESC
        closeUI();
    }
};

// Ortak Kapatma Fonksiyonu
function closeUI() {
    fetch(`https://${GetParentResourceName()}/close`, { 
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    });
}