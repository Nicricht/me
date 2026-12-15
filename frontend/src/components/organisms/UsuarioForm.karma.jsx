import React from "react";
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { FormField } from "../atoms/FormField";
import { UsuarioForm } from "./UsuarioForm";

afterEach(() => cleanup());

describe("FormField con Jasmine y Karma", () => {
  it("asocia la etiqueta, mantiene el valor y propaga cambios", () => {
    const onChange = jasmine.createSpy("onChange");
    render(
      <FormField
        label="Correo electrónico"
        name="correo"
        type="email"
        value="ana@example.com"
        onChange={onChange}
      />,
    );

    const input = screen.getByLabelText("Correo electrónico");
    expect(input.getAttribute("id")).toBe("correo");
    expect(input.getAttribute("type")).toBe("email");
    expect(input.value).toBe("ana@example.com");

    fireEvent.change(input, { target: { value: "nuevo@example.com" } });
    expect(onChange).toHaveBeenCalled();
  });

  it("expone el error de validación mediante ARIA", () => {
    render(
      <FormField
        label="Correo electrónico"
        name="correo"
        error="Ingresa un correo válido."
      />,
    );

    const input = screen.getByLabelText("Correo electrónico");
    expect(input.getAttribute("aria-invalid")).toBe("true");
    expect(input.getAttribute("aria-describedby")).toBe("correo-error");
    expect(screen.getByRole("alert").textContent).toContain("Ingresa un correo válido.");
  });
});

describe("UsuarioForm: propiedades, estado y eventos", () => {
  it("no guarda el formulario cuando faltan datos obligatorios", async () => {
    const onSave = jasmine.createSpy("onSave");
    render(<UsuarioForm onSave={onSave} submitLabel="Crear cuenta" />);

    fireEvent.click(screen.getByRole("button", { name: /crear cuenta/i }));

    expect(screen.getAllByRole("alert").length).toBeGreaterThan(0);
    expect(onSave).not.toHaveBeenCalled();
  });

  it("actualiza el estado controlado y entrega los datos válidos", async () => {
    const onSave = jasmine.createSpy("onSave");
    render(<UsuarioForm onSave={onSave} submitLabel="Crear cuenta" />);

    fireEvent.change(screen.getByLabelText("RUN"), {
      target: { value: "12345678-5" },
    });
    fireEvent.change(screen.getByLabelText("Correo electrónico"), {
      target: { value: "ana@example.com" },
    });
    fireEvent.change(screen.getByLabelText("Nombre"), {
      target: { value: "Ana" },
    });
    fireEvent.change(screen.getByLabelText("Apellidos"), {
      target: { value: "Pérez" },
    });
    fireEvent.change(screen.getByLabelText("Región"), {
      target: { value: "Biobío" },
    });
    fireEvent.change(screen.getByLabelText("Comuna"), {
      target: { value: "Concepción" },
    });
    fireEvent.change(screen.getByLabelText("Dirección"), {
      target: { value: "Avenida Paicaví 123" },
    });

    fireEvent.click(screen.getByRole("button", { name: /crear cuenta/i }));

    await waitFor(() => expect(onSave).toHaveBeenCalledTimes(1));
    const saved = onSave.calls.mostRecent().args[0];
    expect(saved).toEqual(
      jasmine.objectContaining({
        run: "12345678-5",
        correo: "ana@example.com",
        nombre: "Ana",
        apellidos: "Pérez",
        region: "Biobío",
        comuna: "Concepción",
      }),
    );
  });
});
