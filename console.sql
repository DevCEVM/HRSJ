-- INFORMACION GENERAL DE PACIENTES
SELECT c.id                                  as cuenta_id,
       v.id                                  as visita_id,
       u.id                                  as medico_id,
       c.status                              as STATUS,
       p.fullname                            as PACIENTE,
       v.fecha_ingreso                       as FECHA_INGRESO,
       v.fecha_egreso                        as FECHA_EGRESO,
       f.fechaTimbrado                       as FECHA_FACTURA,
       day(v.fecha_ingreso)                  as DIA,
       month(v.fecha_ingreso)                as MES,
       year(v.fecha_ingreso)                 as ANIO,
       c.folioFactura                        as FACTURA,
       c.servicioMedico                      as ASEGURADORA,
       u.fullname                            as MEDICO,
       ne.dx                                 as DIAGNOSTICO,
       coalesce(npq.cxRealizada, ac.cirugia) as CIRUGIA,
       a.inicio_sala                         as INICIO_SALA,
       a.fin_sala                            as FIN_SALA,
       a.inicio_cx                           as INICIO_CX,
       a.fin_cx                              as FIN_CX,
       a.inicio_anestesia                    as INICIO_ANESTESIA,
       a.fin_anestesia                       as FIN_ANESTESIA
FROM sah_hrsj_valle.visitas AS v
         join sah_hrsj_valle.cuentaspacientes AS c ON c.visitaId = v.id
         join sah_hrsj_valle.pacientes AS p ON p.id = v.pacienteId
         left join sah_hrsj_valle.users AS u ON u.id = v.medicoID
         left join sah_hrsj_valle.em_nota_postoperatoria AS npq ON npq.visitaId = v.id
         left join sah_hrsj_valle.em_nota_egreso AS ne ON ne.visitaId = v.id
         left join sah_hrsj_valle.agenda as a on a.visitaId = v.id
         left join sah_hrsj_valle.agenda_cirugias as ac on ac.agendaId = a.id
         left join sah_hrsj_valle.factura as f on f.id = c.facturaId
where c.status < 4
  and v.fecha_ingreso BETWEEN '2020-01-01 00:00' AND '2021-01-01 00:00:00'
;


-- CUENTAS DE PACIENTES
select v.id                                        as visita_id,
       c.id                                        as cuenta_id,
       ta.tipo                                     as ARBOL,
       a.familia                                   as FAMILIA,
       ac.descripcion                              as DESCRIPCION,
       sum(ac.totalPiezas)                         as CANTIDAD,
       sum(ac.costoUnitarioPesos)                  as COSTO,
       sum(ac.costoUnitarioPesos * ac.totalPiezas) as COSTO_TOTAL,
       ac.precio                                   as PRECIO_UNITARIO,
       sum(ac.importe)                             as SUBTOTAL,
       sum(ac.importe - ac.importeConDescuento)    as DESCUENTO,
       sum(ac.iva)                                 as IVA
FROM sah_hrsj_valle.visitas AS v
         join sah_hrsj_valle.cuentaspacientes AS c ON c.visitaId = v.id
         join sah_hrsj_valle.articuloscuenta as ac on ac.cuentaId = c.id
         join sah_hrsj_valle.articulos as a on a.id = ac.articuloId
         left join sah_hrsj_valle.tiposarticulos AS ta on ta.claveOculta = a.claveSah
where v.fecha_ingreso between '2025-01-01 00:00' and '2026-01-01 00:00:00'
  and c.status < 4
group by v.id, c.id, ta.tipo, a.familia, ac.descripcion
;

-- ESPECIALIDADES MEDICOS
SELECT u.id            AS MEDICO_ID,
       me.ESPECIALIDAD AS ESPECIALIDAD
FROM sah_hrsj_valle.users AS u
         left JOIN sah_hrsj_valle.medicoespecialidad me ON me.medicoID = u.id
WHERE u.status = 1
  AND me.ESPECIALIDAD <> 'Medico'
group by u.id, u.fullname
;
-- FAMILIAS
select a.descripcion,
       f.familia
from articulos a
         join familias f on a.familiaId = f.id
where f.familia LIKE '%SUBROGADO%'
;
-- PRODUCTIVIDAD DE CIRUGÍAS
SELECT v.id                                                    as VISITA_ID,
       a.id                                                    as AGENDA_ID,
       h.habitacion                                            as SALA,
       a.inicio_sala                                           as FECHA_INGRESO,
       CONCAT(u.apaterno, ' ', u.amaterno, ' ', u.nombre)      as MEDICO,
       a.fin_cx                                                as FECHA_EGRESO,
       ac.cirugia                                              as PROCEDIMIENTO_AGENDA,
       np.op_realizada                                         as PROCEDIMIENTO_NOTA_POST,
       a.tipo                                                  as TIPO_PROGRAMACION,
       p.fullname                                              as PACIENTE,
       a.diagnostico                                           as DIAGNOSTICO_AGENDA,
       np.dx_post                                              as DIAGNOSTICO_NOTA_POST,
       a.tipo_herida                                           as TIPO_HERIDA,
       COALESCE(DATEDIFF(v.fecha_egreso, v.fecha_ingreso), 0)  as DIAS,
       TIME_FORMAT(TIMEDIFF(a.fin_cx, a.inicio_sala), '%H:%i') as TIEMPO_CX,
       s.servicio                                              as TIPO_CUENTA,
       a.tipo_intervencion                                     as TIPO_REINTERVENCION,
       a.tipo_anestesia                                        as TIPO_ANESTESIA
FROM sah.agenda as a
         LEFT JOIN sah.habitaciones as h on h.id = a.habitacionID
         LEFT JOIN sah.visitas as v on v.id = a.visitaID
         LEFT JOIN sah.agenda_cirugias as ac on ac.agendaId = a.id
         LEFT JOIN sah.pacientes as p on p.id = v.pacienteId
         LEFT JOIN sah.servicios_medicos as s on s.id = v.servicioMedicoId
         LEFT JOIN sah.users as u on u.id = a.medicoID
         LEFT JOIN sah.em_nota_postoperatoria np on a.notaPostID = np.id
where a.status = 2
  and a.fecha between '2026-01-01 00:00:00' and '2027-01-01 00:00:00'
ORDER BY a.fecha ASC
;

-- PRODUCTIVIDAD DE PACIENTES
select p.fullname        as Paciente,
       v.fecha_ingreso   as Fecha_Ingreso,
       v.area            as Area,
       v.fecha_egreso    as Fecha_Egreso,
       v.habitacion      as Habitacion,
       v.servicio_medico as Aseguradora,
       v.motivo_ingreso  as Motivo_Ingreso,
       v.motivo_egreso   as Motivo_Egreso
from sah.visitas v
         join sah.pacientes p on v.pacienteID = p.id
where v.status = 2
;
-- DEDUCIBLE Y COASEGURO
select cp.visitaId          as VISITA,
       cp.id                as CUENTA,
       cp.fecha             as FECHA,
       cp.pacienteId        as PACIENTE_ID,
       p.fullname           as NOMBRE,
       cp.total             as TOTAL,
       cp.deducible         as DEDUCIBLE,
       cp.coaseguroHospital as COASEGURO
from sah_hrsj_valle.cuentaspacientes as cp
         join sah_hrsj_valle.pacientes as p on cp.pacienteId = p.id
Where cp.fecha between '2026-01-01 00:00:00' and '2026-04-01 00:00:00'
  and cp.visitaId is not null
  and cp.servicioMedicoID = 50
;


select *
from cuentaspacientes
-- where id = 638179
;

select *
from pacientes
;