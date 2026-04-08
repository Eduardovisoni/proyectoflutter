import {onCall, HttpsError} from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

// Inicializamos el "Cerebro" con todos los permisos de administrador
admin.initializeApp();

/**
 * Microservicio: registerEmployee
 * Propósito: Crear un nuevo usuario en Firebase Auth y su perfil en Firestore.
 */
export const registerEmployee = onCall(async (request) => {
  // 1. Verificación básica: ¿El que llama está logueado?
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Usuario no identificado.");
  }

  const {email, password, role} = request.data;

  // 2. Validación de datos
  if (!email || !password || !role) {
    throw new HttpsError(
      "invalid-argument",
      "Faltan datos (email, password o role)."
    );
  }

  try {
    // 3. Crear el usuario en Auth (Servidor a Servidor)
    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
    });

    // 4. Crear el documento de perfil en Firestore
    await admin.firestore().collection("users").doc(userRecord.uid).set({
      email: email,
      role: role,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      success: true,
      message: `Empleado ${email} registrado correctamente.`,
      uid: userRecord.uid,
    };
  } catch (error) {
    console.error("Error al registrar:", error);
    const message = error instanceof Error ? error.message : "Error interno";
    throw new HttpsError("internal", message);
  }
});
