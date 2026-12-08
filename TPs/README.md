# TPs — UE 11 : Cancer et génomique, des données NGS aux modèles prédictifs

Deux environnements sont utilisés cette année :

- **Galaxy** pour le TP de variants (navigateur uniquement),
- **Google Colab** pour les TPs `R` (TP 1, TP 2 et les exercices `R_beginner`).

Tout se fait dans un navigateur : vous n'avez **rien à installer** sur votre ordinateur.

## TP Galaxy

- Créez-vous un compte sur <http://usegalaxy.eu>.
- Vous aurez aussi besoin d'IGV pour visualiser les alignements : <http://software.broadinstitute.org/software/igv/download>
  (la version locale est plus réactive ; une version web existe aussi).

## TPs R sur Google Colab (option recommandée)

### 1. Ce qu'il vous faut

- un **compte Google** (n'importe quelle adresse Gmail, ou votre compte universitaire si votre établissement utilise
  Google Workspace) ;
- un navigateur récent ;
- si vous utilisez un compte Google Workspace universitaire : vérifiez que votre administrateur n'a pas désactivé
  Colab (c'est un « service Google supplémentaire » qu'il peut bloquer). Dans le doute, utilisez une adresse Gmail
  personnelle.

Aucun abonnement payant n'est nécessaire : l'offre gratuite de Colab suffit, y compris pour le noyau **R**.

### 2. Ouvrir le notebook de la séance

| Séance | Notebook | Lien direct |
|---|---|---|
| Exercices R (pré-requis, à faire avant) | `R_beginner/Rbeginner-exercices-1-3.ipynb` | <https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_beginner/Rbeginner-exercices-1-3.ipynb> |
| TP 1 — classification supervisée | `R_TP1/src/TP1.ipynb` | <https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1.ipynb> |
| TP 2 — NMF, signatures, survie | `R_TP2/src/TP2.ipynb` | <https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2.ipynb> |
| Challenge Kaggle (modèle de base) | `kaggle/kaggle_starter.ipynb` | <https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/kaggle/kaggle_starter.ipynb> |

Le lien ouvre le notebook en lecture seule dans Colab. Le noyau **R** est déjà indiqué dans le fichier ; si Colab
propose du Python, choisissez `Runtime > Change runtime type > R`.

### 3. Sauvegarder votre travail (à faire en premier)

1. `File > Save a copy in Drive`.
2. Renommez la copie avec votre nom, par exemple `TP1_DUPONT_Marie.ipynb`.
3. À partir de ce moment, Colab sauvegarde automatiquement toutes les quelques secondes **dans votre Google Drive**
   (dossier `Colab Notebooks`). L'onglet du navigateur affiche le nom de votre copie : si vous lisez encore
   « Copy of TP1.ipynb » ou « TP1.ipynb » sans mention de Drive, votre travail n'est pas sauvegardé.

> L'environnement de calcul est **temporaire** : tout ce qui n'est pas dans le notebook (fichiers téléchargés, objets R)
> disparaît à la fin de la session. Vos réponses doivent donc être **dans les cellules du notebook**.

### 4. Exécuter la cellule de préparation (une fois par session)

La première cellule de code installe l'environnement et télécharge les données. Exécutez-la (`Shift+Enter`) et
attendez : **5 à 20 minutes** selon les packages à installer, avec beaucoup de texte qui défile. Elle se termine par un
récapitulatif de votre environnement (`R version`, répertoire courant, liste des données, `Packages: x/y available`).

- Si la session redémarre (`Runtime > Restart session`, déconnexion, inactivité prolongée), **ré-exécutez-la**.
- Une erreur `cannot open the connection` ou `object ... not found` plus loin dans le notebook signifie presque toujours
  que cette cellule n'a pas été exécutée, ou qu'elle a échoué : relancez-la et vérifiez son récapitulatif.

### 5. Travailler

- `Shift+Enter` exécute la cellule courante et passe à la suivante ; le bouton ▶ à gauche d'une cellule fait la même
  chose.
- `Runtime > Run all` exécute tout dans l'ordre (à éviter avant d'avoir compris la cellule de préparation).
- Les cellules marquées `INCLASS WORK` et les `QUESTION` sont à remplir : remplacez `# YOUR WORK HERE` par votre code,
  et rédigez vos réponses dans les cellules de texte (double-clic pour éditer).
- `Ctrl+M B` ajoute une cellule de code, `Ctrl+M M` transforme une cellule en texte.

### 6. Rendre votre travail

Au choix, selon la consigne donnée en séance :

- `File > Download > Download .ipynb` puis déposez le fichier sur l'espace de rendu habituel ;
- ou partagez le notebook Drive en lecture (`Share > Anyone with the link > Viewer`) et envoyez le lien.

**Ne rendez pas le lien du notebook d'origine** (celui de GitHub) : il ne contient pas vos réponses.

## Challenge Kaggle

La participation au challenge compte pour **50 % de la note** du module (cf section 6 du TP 1). Le
notebook `kaggle/kaggle_starter.ipynb` construit une soumission valide en ~2 minutes (lasso multinomial
sur les 735 gènes du Cancer Gene Census, précision ≈ 0,60 sur le jeu de test) : partez de là, puis
améliorez. Il vérifie aussi le format du fichier avant l'envoi — un fichier mal formé est rejeté et
consomme une soumission.

Le lien d'invitation au challenge vous est communiqué en séance. Vous pouvez soumettre au maximum 5
fois par jour ; ne réglez pas vos modèles sur le classement public (395 échantillons seulement),
utilisez une validation croisée sur les données d'entraînement.

## Où sont les fichiers ?

| Élément | Où il vit | Qui le gère |
|---|---|---|
| Notebooks (questions, texte) | dépôt GitHub `gustaveroussy/IFSBM-bigdata` | l'enseignant |
| Vos réponses | **votre** Google Drive, dossier `Colab Notebooks` | vous |
| Code et fonctions utilitaires (`lib/`, `img/`) | clonés dans `/content/IFSBM-bigdata` à chaque session par la cellule de préparation | automatique |
| Données des TPs (matrices, RDS, signatures) | dossier **public** Google Drive « data », téléchargé dans `TPs/R_TPx/data/` par la cellule de préparation | l'enseignant |

Vous n'avez donc **pas** à monter votre Drive dans Colab, ni à copier les données à la main : la cellule de préparation
s'en charge. Si un téléchargement échoue, elle affiche le lien du dossier Drive et la marche à suivre (téléchargement
manuel + dépôt dans `TPs/R_TPx/data/` via le panneau `Files`).

## Dépannage

| Message | Cause | Solution |
|---|---|---|
| `cannot open the connection` / `object 'TcgaDataAll' not found` | cellule de préparation non exécutée ou échouée | relancer la première cellule, vérifier le récapitulatif |
| installation très longue, `installation of package ... had non-zero exit status` | réseau ou miroir saturé | `Runtime > Restart session`, relancer la cellule de préparation |
| session interrompue (« runtime disconnected ») | inactivité ou limite de l'offre gratuite | rouvrir le notebook : vos réponses sont dans Drive, relancer la préparation |
| le noyau est Python | notebook ouvert par un autre lien | `Runtime > Change runtime type > R` |
| quotas / GPU non disponible | offre gratuite, non garanti | sans importance pour ces TPs (calcul CPU uniquement) |

## Option 2 : installation locale (pour utilisateurs avancés)

ATTENTION : l'installation locale demande de savoir utiliser un terminal (`git`, `cd`, `conda`). Si ce n'est pas le cas,
utilisez Colab.

```bash
git clone https://github.com/gustaveroussy/IFSBM-bigdata
cd IFSBM-bigdata
conda env create -f TPs/envs_local/r_tp.yaml        # ou r_tp_apple_silicon.yaml sur Mac M1/M2/M3
conda activate r_tp
bash TPs/envs_local/r_tp.sh                        # ou r_tp_apple_silicon.sh
```

Les données se téléchargent comme dans Colab :

```bash
Rscript -e 'source("TPs/colab/colab_setup.R"); colab_setup("R_TP1", install = FALSE)'
```

Ouvrez ensuite `TPs/R_TP1/src/TP1.Rmd` dans RStudio et cliquez sur `Knit`, ou exécutez les cellules du `.ipynb` avec
Jupyter si vous en avez un.
