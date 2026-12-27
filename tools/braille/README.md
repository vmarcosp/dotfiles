# Galeria em Braille

Rode `./tools/braille.sh` na raiz dos dotfiles. A galeria usa o Neovim sem carregar seu perfil. Funciona offline.

Use as setas ou as teclas de 1 a 7 para escolher a obra. Alterne entre sombra e traço com `s`. As teclas `+` e `-` mudam o tamanho. A galeria reduz a arte quando falta espaço.

Pressione `c` para mudar a cor, espaço para ocultar as legendas, `y` para copiar e `q` para sair.

## Fontes

As artes usam recortes de reproduções do Wikimedia Commons. Cada caractere Braille representa oito pontos em duas colunas e quatro linhas.

Para regenerar os arquivos de texto, baixe as reproduções com 960 pixels de largura. Use os nomes abaixo em uma pasta separada. Execute `python3 tools/braille/generate.py /caminho/da/pasta` com Pillow instalado.

- [`adam.jpg`](https://commons.wikimedia.org/wiki/File:Michelangelo_-_Creation_of_Adam_%28cropped%29.jpg) · Michelangelo - Creation of Adam (cropped).jpg
- [`hands.jpg`](https://commons.wikimedia.org/wiki/File:Michelangelo%2C_Creation_of_Adam_05.jpg) · Michelangelo, Creation of Adam 05.jpg
- [`face.jpg`](https://commons.wikimedia.org/wiki/File:Venus_botticelli_detail.jpg) · Venus botticelli detail.jpg
- [`mona.jpg`](https://commons.wikimedia.org/wiki/File:Mona_Lisa%2C_by_Leonardo_da_Vinci%2C_from_C2RMF_retouched.jpg) · Mona Lisa, by Leonardo da Vinci, from C2RMF retouched.jpg
- [`hare.jpg`](https://commons.wikimedia.org/wiki/File:Albrecht_D%C3%BCrer_-_Hare%2C_1502_-_Google_Art_Project.jpg) · Albrecht Dürer - Hare, 1502 - Google Art Project.jpg
- [`vit.jpg`](https://commons.wikimedia.org/wiki/File:Da_Vinci_Vitruve_Luc_Viatour.jpg) · Da Vinci Vitruve Luc Viatour.jpg
- [`head.jpg`](https://commons.wikimedia.org/wiki/File:Leonardo_da_vinci_-_La_scapigliata.jpg) · Leonardo da vinci - La scapigliata.jpg
