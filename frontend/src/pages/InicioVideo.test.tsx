import { describe, expect, it } from "vitest";
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { DatosProvider } from "../context/DatosContext";
import { App } from "../App";

describe("Recurso audiovisual de inicio", () => {
  it("muestra un video externo con título accesible y proporción adaptable", () => {
    render(
      <MemoryRouter initialEntries={["/"]}>
        <DatosProvider>
          <App />
        </DatosProvider>
      </MemoryRouter>,
    );

    const frame = screen.getByTitle(
      "Ejercicio de orientación vocacional: identifica tus intereses",
    );
    expect(frame).toHaveAttribute(
      "src",
      "https://www.youtube-nocookie.com/embed/yj3D850cfFw",
    );
    expect(frame).toHaveAttribute("loading", "lazy");
    expect(frame).toHaveAttribute("allowfullscreen");
  });
});
