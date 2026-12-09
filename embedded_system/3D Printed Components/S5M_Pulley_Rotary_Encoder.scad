    // Copyright (c) 2020-2024, Nerius Antanas Landys.  All rights reserved.
    // -------------------------------------------+--------------
    // https://www.thingiverse.com/thing:6890043  |  version 1.01
    //
    // This file is public domain.  Use it for any purpose, including commercial
    // applications.  Attribution would be nice, but is not required.  There is no
    // warranty of any kind, including its correctness, usefulness, or safety.

    // The pulleys and belts for these timing belt systems are known as STD or
    // "Super Torque Drive".  The standard pitches/sizes are S2M, S3M, S5M, and
    // S8M.  The less common sizes are S14M (included), S20M (not included), and
    // S4.5M (not included).  For each pitch there are usually standard widths.
    // For example in the S2M and S3M sizes a 6mm belt width is common.  This code
    // generates the pulleys and flanges associated with these systems.


    // Pulley Flange Generator
    ///////////////////////////////////////////////////////////////////////////////

    // The pulley flange is created in -z territory; the outside of flange will be
    // at -thickness and the inside of the flange will be at z = 0.  The parameter
    // 'fraction_angled' indicates how much of the thickness of flange is devoted
    // to the angled section; it should be a value between zero and one, usually
    // around 1/2.
    module sXm_pulley_flange(thickness,  // sXm_pulley_flange_default_thickness().
                             angled_r,  // sXm_pulley_flange_default_angled_r().
                             outer_r,  // See sXm_pulley_flange_default_outer_r().
                             fraction_angled,  // Usually between 1/2 and 2/3.
                             fn)  // How many segments to use, to approx. circle.
    {
        rotate([0, 0, 180]) {  // Align segments w/ other shapes; OpenSCAD bug.
            rotate_extrude($fn= fn, convexity= 10) {
                polygon(points= [ [  0,         0                             ],
                                  [  0,        -thickness                     ],
                                  [  outer_r,  -thickness                     ],
                                  [  outer_r,   fraction_angled * -thickness  ],
                                  [  angled_r,  0                             ] ]);
            }
        }
    }


    ///////////////////////////////////////////////////////////////////////////////
    // Rotational orientation: Pulleys spin around the z axis and a tooth cavity is
    // always centered around the +x axis, at creation.
    // Translational orientation: Pulley tooth profile starts at z = 0 and ends at
    // z = depth.
    ///////////////////////////////////////////////////////////////////////////////

    ///////////////////////////////////////////////////////////////////////////////
    // A quick note regarding the 'wiggle' values, e.g. s2m_wiggle, s3m_wiggle,
    // etc.  This value changes the radius of the tooth carve arc/profile.  A
    // positive wiggle value adds more wiggle between belt tooth and pulley cavity,
    // whereas a negative wiggle value makes the fit between belt tooth & pulley
    // cavity tighter.  The base of tooth cavity (where the flat bottom extremity
    // of belt tooth touches the tooth cavity on the pulley) is unchanged, in its
    // distance from center of pulley rotation.  The wiggle values exist so that
    // the pulley can be tweaked, in order to manufacture one that is optimially
    // gripping and optimally non-binding/efficient.
    ///////////////////////////////////////////////////////////////////////////////

    ///////////////////////////////////////////////////////////////////////////////
    // A note regarding the 'epsilon' values, e.g. s2m_epsilon, s3m_epsilon, etc.
    // These are exposed in order to allow the ability to have the belt fit tighter
    // (or looser) around the pulley.  The epsilon value budges the minor radius of
    // pulley polygonal contour by that amount, outwards.  In other words a
    // positive epsilon value causes the belt to fit tighter, whereas a negative
    // epsilon value causes the belt to fit looser.  These epsilon values should be
    // kept at zero unless you know for certain what you are doing, because pulley
    // contours are already computed to be exact mathematically.
    ///////////////////////////////////////////////////////////////////////////////


    // S2M Section
    ///////////////////////////////////////////////////////////////////////////////

    s2m_pitch    = 2.0;   // Lat. distance between centers of teeth (millimeters).
    s2m_h        = 0.76;  // Height of just the tooth, delta in touch elevation.
    s2m_Lr       = 1.30;  // Determines laterally the center of arc circle (/2).
    s2m_PLD      = 0.254; // Determines height of the center of arc circle.
    s2m_Ra       = 1.30;  // Radius of arc circle, usually the same as 'Lr' value.
    s2m_fillet_r = 0.20;  // Approx. equal to pitch divided by ten, part of spec.
    s2m_wiggle   = 0.005; // Increase "carve radius" by this amount, not in spec.
    s2m_epsilon  = 0.000; // Increase "pulley polygon minor radius" by amount.
    s2m_i        = 0.6;   // Ht. of belt excl. teeth; part of spec, used in flange.

    // Generates the toothed part of pulley, w/o flanges.
    module s2m_pulley_base(n_teeth, depth, segs= 7,
                           wiggle= s2m_wiggle, epsilon= s2m_epsilon) {
        __sXm_pulley_base(
            n_teeth, depth, segs,
            s2m_pitch, s2m_h, s2m_Lr, s2m_PLD, s2m_Ra, s2m_fillet_r,
            wiggle, epsilon); }

    // This is a very close upper bound; the value is not exact.
    function s2m_pulley_base_outer_r(n_teeth)=
        __sXm_pulley_base_outer_radius(n_teeth, s2m_pitch, s2m_PLD);

    // This is a very close lower bound; the value is not exact.
    function s2m_pulley_base_inner_r(n_teeth)=
        __sXm_pulley_base_inner_radius(n_teeth, s2m_pitch, s2m_PLD, s2m_h);

    function s2m_pulley_flange_default_thickness()=
        __sXm_pulley_flange_default_thickness(s2m_pitch);

    function s2m_pulley_flange_default_angled_r(n_teeth)=
        s2m_pulley_base_outer_r(n_teeth) + s2m_i;

    function s2m_pulley_flange_default_outer_r(n_teeth)=
        s2m_pulley_flange_default_angled_r(n_teeth) + s2m_pitch/2;


    // S3M Section
    ///////////////////////////////////////////////////////////////////////////////

    s3m_pitch    = 3.0;
    s3m_h        = 1.14;
    s3m_Lr       = 1.95;
    s3m_PLD      = 0.381;
    s3m_Ra       = 1.95;
    s3m_fillet_r = 0.30;
    s3m_wiggle   = 0.007;
    s3m_epsilon  = 0.000;
    s3m_i        = 0.8;

    // Generates the toothed part of pulley, w/o flanges.
    module s3m_pulley_base(n_teeth, depth, segs= 7,
                           wiggle= s3m_wiggle, epsilon= s3m_epsilon) {
        __sXm_pulley_base(
            n_teeth, depth, segs,
            s3m_pitch, s3m_h, s3m_Lr, s3m_PLD, s3m_Ra, s3m_fillet_r,
            wiggle, epsilon); }

    // This is a very close upper bound; the value is not exact.
    function s3m_pulley_base_outer_r(n_teeth)=
        __sXm_pulley_base_outer_radius(n_teeth, s3m_pitch, s3m_PLD);

    // This is a very close lower bound; the value is not exact.
    function s3m_pulley_base_inner_r(n_teeth)=
        __sXm_pulley_base_inner_radius(n_teeth, s3m_pitch, s3m_PLD, s3m_h);

    function s3m_pulley_flange_default_thickness()=
        __sXm_pulley_flange_default_thickness(s3m_pitch);

    function s3m_pulley_flange_default_angled_r(n_teeth)=
        s3m_pulley_base_outer_r(n_teeth) + s3m_i;

    function s3m_pulley_flange_default_outer_r(n_teeth)=
        s3m_pulley_flange_default_angled_r(n_teeth) + s3m_pitch/2;


    // S5M Section
    ///////////////////////////////////////////////////////////////////////////////

    s5m_pitch    = 5.0;
    s5m_h        = 1.91;
    s5m_Lr       = 3.25;
    s5m_PLD      = 0.480;
    s5m_Ra       = 3.25;
    s5m_fillet_r = 0.50;
    s5m_wiggle   = 0.013;
    s5m_epsilon  = 0.000;
    s5m_i        = 1.5;

    // Generates the toothed part of pulley, w/o flanges.
    module s5m_pulley_base(n_teeth, depth, segs= 7,
                           wiggle= s5m_wiggle, epsilon= s5m_epsilon) {
        __sXm_pulley_base(
            n_teeth, depth, segs,
            s5m_pitch, s5m_h, s5m_Lr, s5m_PLD, s5m_Ra, s5m_fillet_r,
            wiggle, epsilon); }

    // This is a very close upper bound; the value is not exact.
    function s5m_pulley_base_outer_r(n_teeth)=
        __sXm_pulley_base_outer_radius(n_teeth, s5m_pitch, s5m_PLD);

    // This is a very close lower bound; the value is not exact.
    function s5m_pulley_base_inner_r(n_teeth)=
        __sXm_pulley_base_inner_radius(n_teeth, s5m_pitch, s5m_PLD, s5m_h);

    function s5m_pulley_flange_default_thickness()=
        __sXm_pulley_flange_default_thickness(s5m_pitch);

    function s5m_pulley_flange_default_angled_r(n_teeth)=
        s5m_pulley_base_outer_r(n_teeth) + s5m_i;

    function s5m_pulley_flange_default_outer_r(n_teeth)=
        s5m_pulley_flange_default_angled_r(n_teeth) + s5m_pitch/2;


    // S8M Section
    ///////////////////////////////////////////////////////////////////////////////

    s8m_pitch    = 8.0;
    s8m_h        = 3.05;
    s8m_Lr       = 5.20;
    s8m_PLD      = 0.686;
    s8m_Ra       = 5.20;
    s8m_fillet_r = 0.80;
    s8m_wiggle   = 0.020;
    s8m_epsilon  = 0.000;
    s8m_i        = 2.25;

    // Generates the toothed part of pulley, w/o flanges.
    module s8m_pulley_base(n_teeth, depth, segs= 7,
                           wiggle= s8m_wiggle, epsilon= s8m_epsilon) {
        __sXm_pulley_base(
            n_teeth, depth, segs,
            s8m_pitch, s8m_h, s8m_Lr, s8m_PLD, s8m_Ra, s8m_fillet_r,
            wiggle, epsilon); }

    // This is a very close upper bound; the value is not exact.
    function s8m_pulley_base_outer_r(n_teeth)=
        __sXm_pulley_base_outer_radius(n_teeth, s8m_pitch, s8m_PLD);

    // This is a very close lower bound; the value is not exact.
    function s8m_pulley_base_inner_r(n_teeth)=
        __sXm_pulley_base_inner_radius(n_teeth, s8m_pitch, s8m_PLD, s8m_h);

    function s8m_pulley_flange_default_thickness()=
        __sXm_pulley_flange_default_thickness(s8m_pitch);

    function s8m_pulley_flange_default_angled_r(n_teeth)=
        s8m_pulley_base_outer_r(n_teeth) + s8m_i;

    function s8m_pulley_flange_default_outer_r(n_teeth)=
        s8m_pulley_flange_default_angled_r(n_teeth) + s8m_pitch/2;


    // S14M Section
    ///////////////////////////////////////////////////////////////////////////////

    s14m_pitch    = 14.0;
    s14m_h        =  5.3;
    s14m_Lr       =  9.1;
    s14m_PLD      =  1.397;
    s14m_Ra       =  9.1;
    s14m_fillet_r =  1.4;
    s14m_wiggle   =  0.025;
    s14m_epsilon  =  0.000;
    s14m_i        =  4.9;

    // Generates the toothed part of pulley, w/o flanges.
    module s14m_pulley_base(n_teeth, depth, segs= 7,
                            wiggle= s14m_wiggle, epsilon= s14m_epsilon) {
        __sXm_pulley_base(
            n_teeth, depth, segs,
            s14m_pitch, s14m_h, s14m_Lr, s14m_PLD, s14m_Ra, s14m_fillet_r,
            wiggle, epsilon); }

    // This is a very close upper bound; the value is not exact.
    function s14m_pulley_base_outer_r(n_teeth)=
        __sXm_pulley_base_outer_radius(n_teeth, s14m_pitch, s14m_PLD);

    // This is a very close lower bound; the value is not exact.
    function s14m_pulley_base_inner_r(n_teeth)=
        __sXm_pulley_base_inner_radius(n_teeth, s14m_pitch, s14m_PLD, s14m_h);

    function s14m_pulley_flange_default_thickness()=
        __sXm_pulley_flange_default_thickness(s14m_pitch);

    function s14m_pulley_flange_default_angled_r(n_teeth)=
        s14m_pulley_base_outer_r(n_teeth) + s14m_i;

    function s14m_pulley_flange_default_outer_r(n_teeth)=
        s14m_pulley_flange_default_angled_r(n_teeth) + s14m_pitch/2;


    // Implementation/Helper Code
    ///////////////////////////////////////////////////////////////////////////////


    // The following is an explanation of the original polygonal strategy for
    // modeling the pulley contour, explained with S3M as an example.  The revised
    // semi-polygonal strategy relies on the polygonal strategy as its foundation.
    ///////////////////////////////////////////////////////////////////////////////
    //
    // How we are going to approach modeling the pulley is as follows.  Many S3M
    // belts have a little notch on the inside, halfway between the teeth, thereby
    // making the thinnest part of the belt even thinner for a short distance.  The
    // intention behind this notch, I think, is to have the belt bend at exactly
    // that spot.  So, when constructing the pulley, we will imagine a discrete
    // bend (or angle) in that very spot - halfway between the belt teeth.  In
    // other words treat the belt as if it were a bicycle chain where the pivots of
    // that chain find themselves at these thinnest spots of the belt, halfway
    // between teeth, and where the segment of belt between pivots is straight and
    // rigid.  This approach will also simplify the rendering/animating of a belt
    // that is being wrapped around a pulley.
    //
    // Now we need to imagine what I would call a "pitch circumference" around the
    // pulley, which is a regular polygon (straight segments with discrete bends
    // halfway between teeth) formed by the inner kevlar cords (or whatever is in
    // the belt to offer strength and to prevent it from stretching) as they fit
    // the contour of pulley, that being a regular polygon.  The "pitch
    // circumference" regular polygon will be larger than the "pulley outside"
    // regular polygon because of the thickness of belt material, namely because of
    // the small distance between the inner [kevlar] cords and the inside contact
    // patch of the belt between teeth.  That distance in some diagrams is called
    // "PLD".
    //
    // (Furthermore the inner kevlar bead may travel in an arc around the sharp
    // polygonal corner, but that "distance shortcut" is not accounted for, yet.
    // This is accounted for later, explained in the next section, which has to do
    // with properly rounding, with a fillet, the areas of pulley spanning between
    // tooth cavities.)
    //
    // The "pitch circumference", measured as the sum of all segments of length 3.0
    // around the pulley having N teeth, is 3*N.  We're interested in finding the
    // distance from the pulley center of rotation to the midpoint of each line
    // segment of the "pitch circumference" regular polygon.  Explained in
    // different terminology this would be perhaps called "radius of inscribed
    // circle, pertaining to pitch circumference polygon".  Using trigonometry, we
    // note that a right triangle can be formed by dividing a pie slice in two.
    // The thin angle at the center of the pulley will be 180/N degrees; we'll call
    // this angle θ.  We have the length of the short opposite side of the right
    // triangle as pitch/2, which in the case of S3M is 3/2 or 1.5.  We are looking
    // for the length of the adjacent leg (not the hypotenuse).  We will call that
    // L.  So we have
    //
    //              θ == 180/N
    //         tan(θ) == (pitch/2)/L
    //
    // and therefore
    //
    //     L == pitch/(2*tan(θ))      [shorthand]
    //     L == pitch/(2*tan(180/N))  [longhand]  or
    //     L == pitch/Ω               [alternate] where
    //     Ω == 2*tan(θ) .
    //
    // Now according to diagrams of S3M belts the so-called "PLD" distance is
    // 0.381.  We subtract that from L to get one of the distances for drawing the
    // pulley segment.  We still need the distance between corners, which is a
    // slightly scaled distance of 3.0 (the pitch).  If we call
    //
    //     M == L - PLD                     [shorthand]
    //     M == pitch/(2*tan(180/N)) - PLD  [longhand]
    //     M == pitch/Ω - PLD               [alternate]
    //
    // then the following proportion holds true:
    //
    //     S/pitch == M/L
    //
    // and so
    //
    //     S == M*pitch/L                               [shorthand]
    //     S == (pitch/Ω - PLD) * pitch / (pitch/Ω)
    //     S == (pitch/Ω - PLD) * Ω
    //     S == pitch - PLD*Ω                           [longhand/alternate]
    //     S == pitch - 2*PLD*tan(θ)
    //     S == pitch - 2*PLD*tan(180/N)
    //
    // where S is the polygonal segment length on the pulley.  So we are basically
    // finished with drawing the regular polygon.  The only remaining thing is to
    // create the indentation for where the tooth would go.  But in order to do
    // that we assume that the part of the belt between the "bend points" is rigid
    // and is essentially a straight segment.
    //
    // We are going to compute one more quantity in this section only because it is
    // very much related, but it's not needed in the polygonal strategy, because of
    // how we form our "tooth cavity subtrahend/plug" in the code that follows.
    // The additional quantity I am interested in knowing is the distance G ("gap")
    // between the midpoint of segment on polygon having inner radius M and the
    // start of tooth cavity on either side.  We have
    //
    //     Ra*Ra == PLD*PLD + N*N    where
    //         N == G + Lr/2 .
    //
    // Working these out a bit:
    //
    //            N == sqrt(Ra^2 - PLD^2)
    //     G + Lr/2 == sqrt(Ra^2 - PLD^2)
    //            G == sqrt(Ra^2 - PLD^2) - Lr/2   [longhand] .
    //
    // Therefore the remainder of the pulley's polygonal segment on each side of
    // the tooth cavity is
    //
    //     T == S/2 - G                                                 [shorthand]
    //     T == (pitch - PLD*Ω)/2 - sqrt(Ra^2 - PLD^2) + Lr/2
    //     T == (pitch - PLD*Ω + Lr)/2 - sqrt(Ra^2 - PLD^2)
    //     T == (pitch - PLD*2*tan(θ) + Lr)/2 - sqrt(Ra^2 - PLD^2)
    //     T == (pitch + Lr)/2 - (PLD*tan(θ) + sqrt(Ra^2 - PLD^2))
    //     T == (pitch + Lr)/2 - (PLD*tan(180/N) + sqrt(Ra^2 - PLD^2)) .
    //
    ///////////////////////////////////////////////////////////////////////////////
    //
    // Finally I want to offer a lengthy discussion of the consequences of using a
    // fillet on the corner of the pulley polygon.  When we fillet/round that edge,
    // then the distance for the belt to wrap around is decreased, especially if
    // the fillet has a large radius.
    //
    // The maximal radius that we would use on such a rounding fillet would have a
    // radius computed in the following way.  We defined distance T in the previous
    // section.  From that corner of tooth cavity we can imagine extending a
    // perpendicular inwards.  In this way a right triangle is formed, consisting
    // of a corner of the pie slice.  The perpendicular intersects the polygon
    // radial [to nearest polygon vertex] at angle θ.  We have the maximal fillet
    // radius F expressed in this formula:
    //
    //         tan(θ) == T/F
    //              F == T/tan(θ)               [shorthand]
    //              F == 2*T*L/pitch            [alternate, similar triangles] .
    //
    // The distance that the inner kevlar belt bead travels along an arc can now be
    // computed.  We call this "distance along arc" distance C.  The angle swept
    // from edge of cavity to edge of cavity is two times θ and the radius of sweep
    // is F + PLD:
    //
    //     C == (F+PLD) * π*(2*θ)/180
    //     C == (F+PLD) * π*(2*(180/N))/180
    //     C == (F+PLD) * 2*π/N .
    //
    // It is important to note that this distance C is a distance traversed by the
    // belt inner cords; it's NOT the length of arc on outside of pulley.  The
    // radial distance PLD separates the two.
    //
    // The original, corresponding distance traveled by kevlar bead along the
    // polygon (with sharp bends) was distance D:
    //
    //     D == 2*T * (F+PLD)/F .
    //
    // The above was computed using the "similar triangle technique".  Now D is
    // greater than C.  Our goal would be to make them "equal" by budging the
    // original L and/or M values by a tad.
    //
    // We adjust C by adding a little positive value ε to the belt cord curve
    // radius which was originally the quantity F + PLD.
    //
    //     C' == (F+PLD+ε) * 2*π/N .
    //
    // And so, we require that C' be equal to D.  In other words the distance
    // traversed by the inner kevlar belt cord, in one single inter-tooth belt
    // snippet, is the same regardless of pulley contour strategy chosen.  If we
    // figure out this ε value, then that is by how much we budge the radial
    // quantities L and M outwards to achieve our revised pulley, because the
    // pulley cavity gap is unchanged when we make that adjustment.  The new fillet
    // radius F' will then be F + ε.
    //
    //                    C' == D
    //
    //     (F+PLD+ε) * 2*π/N == 2*T * (F+PLD)/F
    //       (F+PLD+ε) * π/N == T * (F+PLD)/F
    //               F+PLD+ε == (N * T * (F+PLD)) / (F * π)
    //                     ε == (N * T * (F+PLD)) / (F * π) - (F+PLD)
    //                     ε == ((F+PLD) * N * T) / (F * π) - (F+PLD)
    //                     ε == (F+PLD) * (N * T / (F * π)) - (F+PLD)
    //                     ε == (F+PLD) * [(N * T / (F * π)) - 1]
    //                     ε == (F+PLD) * (N/π * T/F - 1) .
    //
    // However there are many aliases for T/F.  For example, we could write that as
    // either pitch/(2*L) or tan(θ), or even tan(180/N); and so an alternate way of
    // defining the increment value is
    //
    //                     ε == (F+PLD) * (N*tan(θ)/π - 1) .


    // Constructs the toothed part of pulley, without any flanges.
    module __sXm_pulley_base(n_teeth, depth, segs,             // Inputs.
                             pitch, h, Lr, PLD, Ra, fillet_r,  // Constants.
                             wiggle, addl_epsilon)             // Overrides.
    {
        theta   = 180 / n_teeth;
        omega   = 2 * tan(theta);
        L       = pitch / omega;
        S       = pitch - PLD*omega;
        G       = sqrt(pow(Ra,2)-pow(PLD,2)) - Lr/2;
        T       = S/2 - G;
        ///////////////////////////////////////////////////////////////////////////
        F       = 2*T*L / pitch;
        epsilon = (F+PLD) * (n_teeth*tan(theta)/PI - 1) + addl_epsilon;

        linear_extrude(height= depth, center= false, convexity= 10) {
            polygon(points= __sXm_pulley_complete_outline_points(
                                            tooth    = 0,
                                            n_teeth  = n_teeth,
                                            x_off    = L + epsilon,
                                            h        = h,
                                            Lr       = Lr,
                                            PLD      = PLD,
                                            Ra       = Ra,
                                            f        = fillet_r,
                                            wigl     = wiggle,
                                            F        = F + epsilon,
                                            segs     = floor(max(segs, 3))));
        }
    }


    function __rotate_pt2d_z(pt2d, deg)=
        let (x = 0, y = 1, costh = cos(deg), sinth = sin(deg))
        [ costh*pt2d[x] - sinth*pt2d[y], sinth*pt2d[x] + costh*pt2d[y] ];


    function __rotate_2d_points_z(vect_2d_pts, deg)=
        [ for (i = [0:len(vect_2d_pts)-1]) __rotate_pt2d_z(vect_2d_pts[i], deg) ];


    function __translate_pt2d_x(pt2d, trx)=
        let (x = 0, y = 1)
        [ trx + pt2d[x], pt2d[y] ];


    function __translate_2d_points_x(vect_2d_pts, trx)=
        [ for (i = [0:len(vect_2d_pts)-1])
                                         __translate_pt2d_x(vect_2d_pts[i], trx) ];


    // The two OpenSCAD shortcomings which cause this function to be overly complex
    // are (1) requirement to use recursive functions and (2) inability to rotate
    // or translate points; we do this manually.
    function __sXm_pulley_complete_outline_points(tooth, n_teeth, x_off,
                                                  h, Lr, PLD, Ra, f, wigl, F,
                                                  segs)=
        (tooth == n_teeth) ? [] :
        concat(__rotate_2d_points_z(
                   __translate_2d_points_x(
                       __sXm_pulley_tooth_outline_points(
                               h, Lr, PLD, Ra, f, wigl, F, 360/n_teeth, segs),
                       x_off),
                   (tooth * 360) / n_teeth),
               __sXm_pulley_complete_outline_points(tooth+1, n_teeth, x_off,
                                                    h, Lr, PLD, Ra, f, wigl, F,
                                                    segs));


    // This code looks overly complex because it is; we have to compute fillet
    // paths and the like manually, because we don't want to rely on any external
    // libraries.  Other CAD tools such as OCCT have a built-in fillet capability
    // which greatly simplifies such code.
    function __sXm_pulley_tooth_outline_points(h, Lr, PLD, Ra, f, wigl, F, alpha,
                                               segs)=
        let (E      = Ra + wigl,  // Effective radius of tooth curve.
             l      = -Lr/2,  // Point (0,l) is center of circle having radius E.
             phi    = asin(PLD / Ra),
             j      = -(PLD + F),         // Point (j,k) is the center of circle
             k      = l + Ra * cos(phi),  // having radius F.
             F2     = F - f,
             E2     = E + f,
             Q      = sqrt(pow(j,2) + pow(k-l,2)),  // Dist. between circle ctrs.
             N      = (pow(F2,2) - pow(E2,2) + pow(Q,2)) / (2*Q),  // Perp. xsect.
             mu     = acos(N/F2),
             nu     = atan((k-l)/-j),
             delta  = mu - nu,
             a      = j + F2 * cos(delta),  // Point (a,b) is the center of small
             b      = k + F2 * sin(delta),  // fillet circle.
             gamma0 = asin(-a/E2),
             gamma1 = asin((PLD + h) / E),  // Arc angle at bottom of tooth cavity.
             c_frnt = [ for (i = [0:segs])
                                 [ -E * sin(gamma0 + (i/segs)*(gamma1-gamma0)),
                               -l - E * cos(gamma0 + (i/segs)*(gamma1-gamma0)) ] ],
             c_back = [ for (i = [segs:-1:0])
                                 [ -E * sin(gamma0 + (i/segs)*(gamma1-gamma0)),
                                l + E * cos(gamma0 + (i/segs)*(gamma1-gamma0)) ] ],
             sigma0 = 90 + delta,
             sigma1 = gamma0,
             f_segs = ceil(segs/2),
             f_frnt = [ for (i = [1:f_segs-1])
                            [ a + f * sin(sigma0 + (i/f_segs)*(sigma1-sigma0)),
                             -b + f * cos(sigma0 + (i/f_segs)*(sigma1-sigma0)) ] ],
             f_back = [ for (i = [f_segs-1:-1:1])
                            [ a + f * sin(sigma0 + (i/f_segs)*(sigma1-sigma0)),
                              b - f * cos(sigma0 + (i/f_segs)*(sigma1-sigma0)) ] ],
             alpha0 = delta,
             alpha1 = alpha - delta,
             join   = [ for (i = [0:f_segs])
                            [ j + F * cos(alpha0 + (i/f_segs)*(alpha1-alpha0)),
                              k + F * sin(alpha0 + (i/f_segs)*(alpha1-alpha0)) ] ])
        concat(f_frnt, c_frnt, c_back, f_back, join);


    // Please realize that the pulley is semi-polygonal, not circular.  Returns a
    // very close approximation to the maximum distance of pulley base from the
    // center of rotation.  This is actually an upper bound to the outer radius.
    function __sXm_pulley_base_outer_radius(n_teeth,      // Parameter.
                                            pitch, PLD)=  // Constants.
        let (theta = 180 / n_teeth)
        pitch / (2*sin(theta)) - PLD / cos(theta);


    // Returns a very close approximation to the minimum distance between the
    // pulley tooth profile and the center of rotation.  Such a point happens to be
    // at the center of the tooth cavity.  This is actually a lower bound to the
    // inner radius.
    function __sXm_pulley_base_inner_radius(n_teeth,         // Parameter.
                                            pitch, PLD, h)=  // Constants.
        let (theta = 180 / n_teeth)
        pitch / (2*tan(theta)) - (PLD + h);


    // We want this function to "fudge" the following values:
    //    pitch | flange
    //   -------+-------
    //    2     | 1.0
    //    3     | 1.0
    //    5     | 1.5
    //    8     | 2.5
    //   -------+-------
    function __sXm_pulley_flange_default_thickness(pitch)=
        ceil(pitch * 0.57) / 2;


    // S5M Timing Belt Pulley
    n_teeth = 16;
    pulley_width = 10;

    // D-shaped bore
    bore_diameter = 6.2;
    bore_radius = bore_diameter / 2;
    d_flat = 2.5;


    module d_bore(height) {

        difference() {

            // Circular bore
            cylinder(
                h = height,
                r = bore_radius,
                $fn = 100
            );

            // Remove material to create the flat
            translate([
                -bore_radius - 1,
                -bore_radius - 1,
                -1
            ])
            cube([
                2 * bore_radius + 2,
                bore_radius + 1 - d_flat,
                height + 2
            ]);
        }
    }


    // Belt-retaining flanges
    flange_gap = 0.5;  // Clearance between each end of the belt track and a flange.
    flange_thickness = s5m_pulley_flange_default_thickness();
    flange_angled_r = s5m_pulley_flange_default_angled_r(n_teeth);
    flange_outer_r = s5m_pulley_flange_default_outer_r(n_teeth);
    flange_fn = 100;
    flange_fraction_angled = 0.5;

    difference() {

        // Join the toothed pulley body and both retaining flanges.
        union() {

            // S5M pulley body: z = 0 to pulley_width.
            s5m_pulley_base(
                n_teeth = n_teeth,
                depth = pulley_width
            );

            // Bottom flange: starts 0.5 mm before the belt track.
            translate([0, 0, -flange_gap])
                sXm_pulley_flange(
                    thickness = flange_thickness,
                    angled_r = flange_angled_r,
                    outer_r = flange_outer_r,
                    fraction_angled = flange_fraction_angled,
                    fn = flange_fn
                );

            // Top flange: starts 0.5 mm beyond the belt track.
            translate([0, 0, pulley_width + flange_gap])
                mirror([0, 0, 1])
                    sXm_pulley_flange(
                        thickness = flange_thickness,
                        angled_r = flange_angled_r,
                        outer_r = flange_outer_r,
                        fraction_angled = flange_fraction_angled,
                        fn = flange_fn
                    );
        }

        // D-shaped motor shaft bore, extended through both flanges.
        translate([0, 0, -flange_thickness - flange_gap - 1])
            d_bore(pulley_width + 2 * (flange_thickness + flange_gap) + 2);
    }
