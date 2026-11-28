<p align="center">
  <img src="App/copyIt/copyIt/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png"  
       width="256"
       height="256"
    />
</p>
<p align="center">
    A small application for selecting and copying text from your screen
</p>

<p align="center">
<img width="800" height="456" alt="CopyItDemonstration" src="https://github.com/user-attachments/assets/a6ad8478-7190-44aa-b290-a7253963fa1c" />
</p>

CopyIt uses Apple's Vision API for reading text from an image and
saving it inside your clipboard. The whole application is really
tine and just have a single button in the menubar.

<p align="center">
<img width="242" height="86" alt="Captura de Tela 2026-11-28 às 13 13 37" src="https://github.com/user-attachments/assets/2cb6a7b6-1ae4-4367-a833-b404db723158" />
</p>

You can also use the script version from the terminal by typing
```bash
swift "./the script directory"
```
Out of the box, the app supports only English and Brazilian Portuguese.

To add support for other languages, you'll need to modify the source code and recompile the app in Xcode.

In the source code, locate the `recognitionLanguages` property:

 ```swift
 request.recognitionLanguages = [
            Locale.Language(identifier: "pt-BR"), Locale.Language(identifier: "en-US"),
            //add more language identifiers here
        ]
```
When you run the app, macOS may prompt you to download the corresponding language recognition assets if they aren't already installed.
