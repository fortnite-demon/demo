{{/* vim: set filetype=mustache */}}

{{/* Expand default chart name */}}
{{- define "ollama.name" }}
{{- print (default .Chart.Name .Values.nameOverride) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Create fully qualified chart name */}}
{{- define "ollama.fullName" }}
{{- if .Values.fullNameOverride }}
{{- .Values.fullNameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := (include "ollama.name" .) }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "ollama.labels" }}
{{- $default := fromYaml (include "ollama.defaultLabels" .context) }}
{{- $selector := fromYaml (include "ollama.selectorLabels" .context) }}
{{- $global := .context.Values.global.labels }}
{{- $local := dict }}
{{- if .local }}
{{- $local = .local.labels }}
{{- end }}
{{- toYaml (merge $default $global $local $selector) }}
{{- end }}

{{- define "ollama.selectorLabels" }}
release: {{ .Release.Name }}
app: {{ include "ollama.name" . }}
{{- end }}

{{- define "ollama.defaultLabels" }}
helm.sh/chart: {{ include "ollama.chart" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kuberentes.io/version: {{ .Chart.AppVersion }} 
{{- end }}

{{- define "ollama.chart" }}
{{- printf "%s-%s" .Chart.Name .Chart.AppVersion }}
{{- end }}

{{- define "ollama.namespace" }}
{{- default .Release.Namespace .Values.namespace }}
{{- end }}

{{- define "ollama.server" }}
{{- printf "%s-%s" "server" (include "ollama.fullName" .) }}
{{- end }}
