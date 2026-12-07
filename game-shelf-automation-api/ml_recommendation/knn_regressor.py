import numpy as np
import math
import numpy as np

class KNN_Regressor():
    def __init__(self, k):
        self.k = k


    def fit(self, x_train, y_train) -> None:
        self.x_train = np.asarray(x_train, dtype=float)
        self.y_train = np.asarray(y_train, dtype=float)

        self.m, self.n = self.x_train.shape


    def predict(self, x_test):
        x_test = np.asarray(x_test)

        y_predict = []

        for x in x_test:
            neighbour_indices, similarities = self.find_neighbours(x)

            neighbour_ratings = self.y_train[neighbour_indices]

            if np.sum(similarities) == 0:
                predicted_rating = np.mean(neighbour_ratings)

            else:
                predicted_rating = (np.dot(similarities, neighbour_ratings) / np.sum(similarities))

            y_predict.append(predicted_rating)

        return np.array(y_predict)


    def find_neighbours(self, x):
        cosine_similarities = np.zeros(self.m)

        for i in range(self.m):
            cs = self.cosine_similarity(x, self.x_train[i])
            cosine_similarities[i] = cs

        neighbour_indices = np.argsort(cosine_similarities)[::-1][:self.k]

        neighbour_similarities = cosine_similarities[neighbour_indices]

        return neighbour_indices, neighbour_similarities


    def cosine_similarity(self, x, x_train):
        dot_product = np.dot(x, x_train)

        x_magnitude = math.sqrt(sum(n ** 2 for n in x))

        x_train_magnitude = math.sqrt(sum(n ** 2 for n in x_train))

        if x_magnitude == 0 or x_train_magnitude == 0:
            return 0.0

        return dot_product / (x_magnitude * x_train_magnitude)
