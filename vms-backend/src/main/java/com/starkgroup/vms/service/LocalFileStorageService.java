package com.starkgroup.vms.service;

import com.starkgroup.vms.exception.FileStorageException;
import com.starkgroup.vms.exception.ResourceNotFoundException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@Slf4j
@Service
public class LocalFileStorageService implements FileStorageService {

    private final Path uploadRoot;

    public LocalFileStorageService(@Value("${app.storage.upload-dir:uploads}") String uploadDir) {
        this.uploadRoot = Paths.get(uploadDir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(this.uploadRoot);
        } catch (IOException ex) {
            throw new FileStorageException("Could not initialize upload directory: " + this.uploadRoot, ex);
        }
    }

    @Override
    public String storeFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Uploaded file must not be empty");
        }

        String originalName = StringUtils.cleanPath(
                file.getOriginalFilename() != null ? file.getOriginalFilename() : "document"
        );
        if (originalName.contains("..")) {
            throw new IllegalArgumentException("Invalid file name: " + originalName);
        }

        String safeBaseName = originalName.replaceAll("[^a-zA-Z0-9._-]", "_");
        String storedFileName = UUID.randomUUID() + "_" + safeBaseName;
        Path targetLocation = resolveSafePath(storedFileName);

        try (InputStream inputStream = file.getInputStream()) {
            Files.copy(inputStream, targetLocation, StandardCopyOption.REPLACE_EXISTING);
            log.debug("Stored file '{}' as '{}'", originalName, storedFileName);
            return storedFileName;
        } catch (IOException ex) {
            throw new FileStorageException("Failed to store file " + originalName, ex);
        }
    }

    @Override
    public Resource loadFileAsResource(String storedFileName) {
        try {
            Path filePath = resolveSafePath(storedFileName);
            Resource resource = new UrlResource(filePath.toUri());
            if (resource.exists() && resource.isReadable()) {
                return resource;
            }
            throw new ResourceNotFoundException("Document file", "name", storedFileName);
        } catch (MalformedURLException ex) {
            throw new ResourceNotFoundException("Document file", "name", storedFileName);
        }
    }

    @Override
    public void deleteFile(String storedFileName) {
        if (!StringUtils.hasText(storedFileName)) {
            return;
        }
        try {
            Path filePath = resolveSafePath(storedFileName);
            Files.deleteIfExists(filePath);
        } catch (IOException ex) {
            log.warn("Could not delete file '{}': {}", storedFileName, ex.getMessage());
        }
    }

    private Path resolveSafePath(String fileName) {
        Path resolved = this.uploadRoot.resolve(fileName).normalize();
        if (!resolved.startsWith(this.uploadRoot)) {
            throw new IllegalArgumentException("Cannot access file outside upload directory");
        }
        return resolved;
    }
}
