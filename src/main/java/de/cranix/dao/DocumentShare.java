package de.cranix.dao;

import com.fasterxml.jackson.annotation.JsonIgnore;
import javax.persistence.*;
import javax.validation.constraints.Size;
import java.util.Date;
import java.util.List;

/**
 * External share of a document.
 * Each share owns a token session whose gotoPath points to the trusted viewer
 * page of the document (trusted/externalDocumentAccess/&lt;documentId&gt;). The share
 * records who got access (an internal user and/or an email address), for how
 * long (validFrom / validUntil) and whether the recipient may write.
 */
@Entity
@Table(name="DocumentShares")
@NamedQueries({
        @NamedQuery(
                name="DocumentShare.findByDocument",
                query="SELECT s FROM DocumentShare s WHERE s.document.id=:documentId ORDER BY s.created DESC"
        ),
        @NamedQuery(
                name="DocumentShare.findByToken",
                query="SELECT s FROM DocumentShare s WHERE s.token=:token"
        )
})
public class DocumentShare extends AbstractEntity {

    @ManyToOne
    @JsonIgnore
    @JoinColumn(name="document_id", columnDefinition ="BIGINT UNSIGNED")
    private Document document;

    /**
     * The internal CRANIX user the document was shared with.
     * Null for external recipients that are only known by their email address.
     */
    @ManyToOne
    @JoinColumn(name="sharedWith_id", columnDefinition ="BIGINT UNSIGNED")
    private User sharedWith;

    /**
     * The group the share was created for. When a document is shared with a
     * group one share per member is created; this field documents the origin.
     */
    @ManyToOne
    @JoinColumn(name="sharedGroup_id", columnDefinition ="BIGINT UNSIGNED")
    private Group sharedGroup;

    @Column(name = "emailAddress", length = 256)
    @Size(max=256, message="emailAddress must not be longer then 256 characters.")
    private String emailAddress = "";

    @Convert(converter=BooleanToStringConverter.class)
    @Column(name = "mayWrite", columnDefinition = "CHAR(1) DEFAULT 'N'")
    private Boolean mayWrite = false;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "validFrom")
    private Date validFrom;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "validUntil")
    private Date validUntil;

    @Column(name = "token", length = 128)
    private String token = "";

    @Transient
    private Long documentId;

    @Transient
    private Long userId;

    @Transient
    private Long groupId;

    @Transient
    private List<Long> userIds;

    @Transient
    private List<Long> groupIds;

    public DocumentShare() {
        super();
    }

    public Document getDocument() {
        return document;
    }

    public void setDocument(Document document) {
        this.document = document;
    }

    public Long getDocumentId() {
        return this.document != null ? this.document.getId() : this.documentId;
    }

    public void setDocumentId(Long documentId) {
        this.documentId = documentId;
    }

    public User getSharedWith() {
        return sharedWith;
    }

    public void setSharedWith(User sharedWith) {
        this.sharedWith = sharedWith;
    }

    public Long getUserId() {
        return this.sharedWith != null ? this.sharedWith.getId() : this.userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public Group getSharedGroup() {
        return sharedGroup;
    }

    public void setSharedGroup(Group sharedGroup) {
        this.sharedGroup = sharedGroup;
    }

    public Long getGroupId() {
        return this.sharedGroup != null ? this.sharedGroup.getId() : this.groupId;
    }

    public void setGroupId(Long groupId) {
        this.groupId = groupId;
    }

    public List<Long> getUserIds() {
        return userIds;
    }

    public void setUserIds(List<Long> userIds) {
        this.userIds = userIds;
    }

    public List<Long> getGroupIds() {
        return groupIds;
    }

    public void setGroupIds(List<Long> groupIds) {
        this.groupIds = groupIds;
    }

    public String getEmailAddress() {
        return emailAddress;
    }

    public void setEmailAddress(String emailAddress) {
        this.emailAddress = emailAddress;
    }

    public Boolean getMayWrite() {
        return mayWrite;
    }

    public void setMayWrite(Boolean mayWrite) {
        this.mayWrite = mayWrite;
    }

    public Date getValidFrom() {
        return validFrom;
    }

    public void setValidFrom(Date validFrom) {
        this.validFrom = validFrom;
    }

    public Date getValidUntil() {
        return validUntil;
    }

    public void setValidUntil(Date validUntil) {
        this.validUntil = validUntil;
    }

    public String getToken() {
        return token;
    }

    public void setToken(String token) {
        this.token = token;
    }
}
