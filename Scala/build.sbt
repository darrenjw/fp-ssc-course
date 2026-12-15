// build.sbt

name := "ML-GA"

version := "0.1-SNAPSHOT"

scalacOptions ++= Seq(
  "-unchecked", "-deprecation", "-feature", "-language:higherKinds",
  "-language:implicitConversions", "-Ykind-projector:underscores"
)

enablePlugins(MdocPlugin)

mdocOut := file("md/")

libraryDependencies  ++= Seq(
  "org.scalameta" %% "munit" % "1.3.6" % Test,
  "org.scalameta" %% "munit-scalacheck" % "1.3.1" % Test,
  "org.typelevel" %% "discipline-munit" % "2.0.0" % Test,
  "org.typelevel" %% "cats-laws" % "2.13.0" % Test,
  "org.scalanlp" %% "breeze" % "2.1.0",
  "org.scala-lang.modules" %% "scala-parallel-collections" % "1.3.0",
  "com.github.haifengl" %% "smile-scala" % "3.1.1",
  "org.typelevel" %% "cats-core" % "2.13.0"
)

scalaVersion := "3.3.9"


// eof

