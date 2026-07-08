// Adapted from the original examples/simple_tracking.cpp. 

#include <motcpp/motcpp.hpp>
#include <unordered_map>

Eigen::MatrixXf simulate(int frame);

constexpr int MIN_HITS = 3;

std::unordered_map<int, int> first_tracked;

int main() {
    motcpp::trackers::Sort sort(
        0.3f,        /* det_thresh */
        30,          /* max_age */
        50,          /* max_obs */
        MIN_HITS,    /* min_hits */
        0.3f         /* iou_threshold */
    );

    // Dummy image - unimportant for SORT
    cv::Mat dummy_img = cv::Mat::zeros(480, 640, CV_8UC3);

    for ( int i = 0; i < 10; i++ ) {
        Eigen::MatrixXf detections = simulate(i);
        Eigen::MatrixXf tracks = sort.update(detections, dummy_img);

        size_t count = 0;
        std::vector<bool> tracked(detections.rows(), false);
        std::vector<int>  tracker_ids(detections.rows());

        for ( int j = 0; j < tracks.rows(); j++ ) {
            int detection_index = tracks(j, 7);
            int tracker_id = tracks(j, 4);

            if ( !first_tracked.count(tracker_id) )
                first_tracked[tracker_id] = i;
            count ++;
        }

        if ( count != detections.rows() )
            std::cout << "Frame " << i
                      << " of the " << detections.rows() 
                      << " detections, " << count 
                      << " were tracked" << std::endl;
        else
            std::cout << "Frame " << i
                      << " all detections tracked" << std::endl;
    }

    for ( const auto& p: first_tracked )
        std::cout << "Tracker id " << p.first
                  << " was first tracked in frame " << p.second
                  << std::endl;

    std::cout << "Note that trackers in the first MIN_HITS frames will be"
              << " immediately tracked. Only 1 was added past this point, at frame MIN_HITS."
              << std::endl;
}

Eigen::MatrixXf simulate(int frame) {
    int count = frame > MIN_HITS ? 3 : 2;
    
    Eigen::MatrixXf detections(count, 6);

    // Object 1: moving right
    detections(0, 0) = 50.0f + frame * 10.0f;  // x1
    detections(0, 1) = 100.0f;                 // y1
    detections(0, 2) = 150.0f + frame * 10.0f; // x2
    detections(0, 3) = 200.0f;                 // y2
    detections(0, 4) = 0.8f;                   // conf
    detections(0, 5) = 0.0f;                   // cls
    
    // Object 2: moving down
    detections(1, 0) = 300.0f;                 // x1
    detections(1, 1) = 50.0f + frame * 8.0f;   // y1
    detections(1, 2) = 400.0f;                 // x2
    detections(1, 3) = 150.0f + frame * 8.0f;  // y2
    detections(1, 4) = 0.75f;                  // conf
    detections(1, 5) = 1.0f;                   // cls
    
    // Object 3: moving diagonally only after MIN_HITS
    if ( frame > MIN_HITS ) {
        detections(2, 0) = 450.0f + frame * 5.0f;  // x1
        detections(2, 1) = 200.0f + frame * 6.0f;  // y1
        detections(2, 2) = 550.0f + frame * 5.0f;  // x2
        detections(2, 3) = 300.0f + frame * 6.0f;  // y2
        detections(2, 4) = 0.7f;                   // conf
        detections(2, 5) = 2.0f;                   // cls
    }

    return detections;
}